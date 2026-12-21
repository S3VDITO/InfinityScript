// hotload.cpp - TeknoGSC: compile a .gsc source to (stack, code) in memory with xensik's gsc-tool
// (xsk-gsc, IW5 PC/server). Exposes a plain C ABI so the C loader (hook_core.h) can call it.
// Drop custom_scripts\<engine-name>.gsc next to the server: on first fetch the loader compiles
// it and caches the result as <engine-name> + .code, exactly as pack_gsc.py would have produced.
#include <windows.h>
#include <string>
#include <vector>
#include <filesystem>
#include <fstream>
#include <cstring>
#include <cstdio>

#include "xsk/stdinc.hpp"
#include "xsk/gsc/context.hpp"
#include "xsk/gsc/engine/iw5_pc.hpp"
#include "xsk/utils/file.hpp"
#include "xsk/utils/zlib.hpp"

namespace fs = std::filesystem;
namespace gsc = xsk::gsc;

static fs::path g_workdir;   // where stock .gscbin includes live (custom_scripts\stock)
static bool     g_ready = false;

// include lookup, in order: <custom_scripts>/<name> (other custom .gsc sources live there),
// then <custom_scripts>/stock/<tokenid>.gscbin, then <custom_scripts>/stock/<name>.gscbin.
// The compiler asks for "<name>.gsc" first (load_include) and falls back to the .gscbin itself.
static gsc::context::fs_callback make_fs_read(fs::path const& customDir, fs::path const& stockDir)
{
    return [&customDir, &stockDir](gsc::context const* ctx, std::string const& name) -> std::pair<gsc::buffer, std::vector<xsk::u8>>
    {
        auto const rel = fs::path{ name }.replace_extension("").generic_string();   // "maps/mp/_utility"
        std::vector<fs::path> candidates;
        candidates.push_back(customDir / fs::path{ rel + ".gsc" });
        auto id = ctx->token_id(rel);
        if (id > 0) candidates.push_back(stockDir / fs::path{ std::to_string(id) + ".gscbin" });
        candidates.push_back(stockDir / fs::path{ rel + ".gscbin" });
        candidates.push_back(stockDir / fs::path{ rel + ".gsh" });

        fs::path path;
        for (auto const& c : candidates) if (fs::exists(c)) { path = c; break; }

        if (path.empty())
            throw std::runtime_error("include not found: " + name);

        auto data = xsk::utils::file::read(path);
        auto const ext = path.extension().string();

        if (ext == ".gsc" || ext == ".gsh")
            return { gsc::buffer{}, data };

        gsc::asset s;
        s.deserialize(data);
        auto stk = xsk::utils::zlib::decompress(s.buffer, s.length);
        auto* owned = new std::vector<xsk::u8>(std::move(s.bytecode));
        return { { owned->data(), owned->size() }, stk };
    };
}

// Build a stack map (what DB_ReadRawFile delivers) from the assembler output.
// gsc-tool's asset format is "GSC\0 | u32 clen | u32 len | u32 blen | zlib(stack) | code": we
// need the raw stack, so we serialize to that format and unpack it again (one place, one truth).
static bool unpack_asset(std::vector<xsk::u8> const& bin, std::vector<xsk::u8>& stack, std::vector<xsk::u8>& code)
{
    size_t n = 0; while (n < bin.size() && bin[n]) n++; if (n >= bin.size()) return false;
    size_t p = n + 1; if (p + 12 > bin.size()) return false;
    auto rd32 = [&](size_t o) -> xsk::u32 { xsk::u32 v; std::memcpy(&v, bin.data() + o, 4); return v; };
    xsk::u32 clen = rd32(p), len = rd32(p + 4), blen = rd32(p + 8); p += 12;
    if (p + clen + blen > bin.size()) return false;
    stack = xsk::utils::zlib::decompress(std::vector<xsk::u8>(bin.begin() + p, bin.begin() + p + clen), len); p += clen;
    code.assign(bin.begin() + p, bin.begin() + p + blen);
    return true;
}

// One context for token lookups (the IW5 PC token table, ~31k names). Created once.
static gsc::iw5_pc::context* TokenCtx()
{
    static gsc::iw5_pc::context* ctx = nullptr;
    if (!ctx) ctx = new gsc::iw5_pc::context(gsc::instance::server, gsc::system::pc32);
    return ctx;
}

// The engine asks for stock scripts by their token id, passed as a decimal string ("987" =
// maps/mp/gametypes/_globallogic). Translate it to the engine path so custom_scripts/<path>.gsc
// can override it. Returns 0 when the id is unknown.
extern "C" int HotTokenName(unsigned long id, char* out, int outLen)
{
    try
    {
        if (!out || outLen <= 0) return 0;
        out[0] = 0;
        auto name = TokenCtx()->token_name(static_cast<xsk::u32>(id));
        if (name.empty() || name.starts_with("_id_")) return 0;   // unknown id: token_name returns "_id_XXXX"
        strncpy(out, name.c_str(), outLen - 1); out[outLen - 1] = 0;
        return 1;
    }
    catch (...) { return 0; }
}

extern "C" int HotCompile(const char* gscPath, const char* workdir, int noTokenSlots,
                          unsigned char** outStack, unsigned long* outStackLen,
                          unsigned char** outCode, unsigned long* outCodeLen, char* err, int errLen)
{
    *outStack = NULL; *outCode = NULL; *outStackLen = 0; *outCodeLen = 0;
    if (err && errLen > 0) err[0] = 0;

    try
    {
        auto ctx = std::make_unique<gsc::iw5_pc::context>(gsc::instance::server, gsc::system::pc32);
        ctx->set_no_token_slots(noTokenSlots != 0);
        // workdir = <custom_scripts>/stock ; custom .gsc sources sit one level up
        fs::path stockDir{ workdir }, customDir = stockDir.parent_path();
        ctx->init(gsc::build::prod, make_fs_read(customDir, stockDir), {});

        auto data = xsk::utils::file::read(fs::path{ gscPath });
        auto asm_ = ctx->compiler().compile(std::string{ gscPath }, data);
        auto [code, stack, files] = ctx->assembler().assemble(*asm_);

        // serialize -> asset, then unpack the raw stack (the engine wants the uncompressed map)
        gsc::asset a; a.name = "GSC";
        a.bytecode.assign(code.data, code.data + code.size);
        a.length = static_cast<xsk::u32>(stack.size);
        a.buffer = xsk::utils::zlib::compress(std::vector<xsk::u8>(stack.data, stack.data + stack.size));
        a.compressed_length = static_cast<xsk::u32>(a.buffer.size());
        a.bytecode_length = static_cast<xsk::u32>(a.bytecode.size());
        auto bin = a.serialize();

        std::vector<xsk::u8> rawStack, rawCode;
        if (!unpack_asset(bin, rawStack, rawCode)) { if (err) _snprintf(err, errLen, "unpack failed"); return 0; }

        *outStack = (unsigned char*)HeapAlloc(GetProcessHeap(), 0, rawStack.size() ? rawStack.size() : 1);
        *outCode  = (unsigned char*)HeapAlloc(GetProcessHeap(), 0, rawCode.size() ? rawCode.size() : 1);
        memcpy(*outStack, rawStack.data(), rawStack.size());
        memcpy(*outCode, rawCode.data(), rawCode.size());
        *outStackLen = (unsigned long)rawStack.size();
        *outCodeLen = (unsigned long)rawCode.size();
        return 1;
    }
    catch (std::exception const& e)
    {
        if (err) _snprintf(err, errLen, "%s", e.what());
        return 0;
    }
    catch (...)
    {
        if (err) _snprintf(err, errLen, "unknown compiler error");
        return 0;
    }
}
