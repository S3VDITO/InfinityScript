namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Text;

    /// <summary>
    /// A GSC array or struct value. Wraps a live engine VM object by its
    /// variable id — every read walks the engine's variable tables directly on
    /// the game thread — or holds values produced on the C# side.
    /// </summary>
    /// <remarks>
    /// <para>Engine layouts are for iw5mp_server.exe 1.4.382 and were verified
    /// by rizin disassembly of the shipped server binary. A ScriptArray
    /// is read-only: values may be read, but a ScriptArray cannot be pushed
    /// back onto the GSC stack.</para>
    /// <para>Instances stay valid only for the current script invocation — the
    /// engine may free or rehash its objects between frames.</para>
    /// </remarks>
    public class ScriptArray
    {
        // ---- engine tables (iw5mp_server.exe 1.4.382) ----------------------
        private const int ObjectTable = 0x1CFBB00;     // + varId * 8
        private const int FirstChildTable = 0x1D43B00; // + varId * 4
        private const int ChildTable = 0x1D87B00;      // + (slot + pool) * 16
        private const int StringPoolPointer = 0x1CBB980; // *(int*) -> char base, string id * 12
        private const int EntityVarCache = 0x78D2A2;   // + entNum * 12: u16 cached varId @ +0
        private const int MaxVarId = 0x9000;           // object table 0x1CFBB00..0x1D43B00: 0x48000 / 8
        private const int MaxChildSlot = 0xC800;       // child slots per pool
        private const int StackBasePointerOffset = 0x6F218; // dword inside TeknoMW3S.dll

        // order table (FirstChildTable + varId * 4): +0 = head of the list (newest),
        // +2 = tail (oldest). Appends go to the tail, so the true GSC array order
        // (first inserted first) starts at the tail and follows the "newer" links.
        private const int ObjSizeOffset = 2;     // u16: element count (arrays), entnum (entities)
        private const int ObjKindOffset = 4;     // u8: 19 struct / 21 entity / 22 array
        private const int ObjClassnumOffset = 5; // u16 (entities: part of the packed entref)

        // child record (ChildTable + (slot + pool) * 16)
        private const int ChildValueOffset = 0;  // s32: raw int/float bits, varId, string id or pool pointer
        private const int ChildTypeOffset = 6;   // u8: 0 empty, 1 entity, 2 string, 3 istring, 4 vector, 5 float, 6 int
        private const int ChildKeyLowOffset = 7; // u8
        private const int ChildKeyHighOffset = 8; // u16; key24 = low | high << 8
        private const int ChildNextOffset = 14;  // u16 toward the newer sibling

        // child pools are selected by the parent's varId parity ((varId & 1) * MaxChildSlot)
        private const int MaxSiblingWalk = MaxChildSlot; // chain guard against corrupt links

        // 24-bit key encoding (thresholds verified at 0x4DB557 / 0x4D991D)
        private const int KeyStringMax = 0x10000; // key <  this: string id
        private const int KeyEntityMax = 0x19000; // key <  this: entity var id + 0x10000
        private const int KeyIntBase = 0x800000;  // else:   int key + 0x800000

        /// <summary>Object kind byte: keyed struct.</summary>
        internal const int KindStruct = 19;

        /// <summary>Object kind byte: entity.</summary>
        internal const int KindEntity = 21;

        /// <summary>Object kind byte: indexed array.</summary>
        internal const int KindArray = 22;

        private const int MaxStringLength = 1024;
        private const int MaxDumpItems = 16;
        private const int MaxStringId = 0x8000;

        private readonly int _varId; // engine VM variable id; -1 for managed arrays
        private readonly List<Parameter> _managedKeys;
        private readonly List<Parameter> _managedValues;

        private static int _moduleBase; // TeknoMW3S.dll base address, resolved once (P/Invoke is expensive)

        private ScriptArray(int varId, byte kind)
        {
            _varId = varId;
            Kind = kind;
        }

        private ScriptArray(List<Parameter> keys, List<Parameter> values)
        {
            _varId = -1;
            _managedKeys = keys;
            _managedValues = values;
            Kind = KindArray;
        }

        /// <summary>19 = keyed struct, 22 = indexed array (21 entities never wrap).</summary>
        public int Kind { get; }

        /// <summary>True when this array was produced on the C# side and has no engine object behind it.</summary>
        public bool IsManaged => _varId < 0;

        /// <summary>Engine VM variable id of the wrapped object (-1 for managed arrays).</summary>
        public int VarId => _varId;

        /// <summary>Diagnostics of the last FromStackIndex call (slot bytes, kind byte, accept decision).</summary>
        public static string LastStackDiagnostic { get; internal set; }

        /// <summary>Raw engine record fields, for diagnostics only.</summary>
        public unsafe string DumpRaw()
        {
            if (IsManaged)
            {
                return "managed";
            }

            int record = ObjectTable + (_varId * 8);
            int order = FirstChildTable + (_varId * 4);
            return $"varId={_varId} kind={*(byte*)(record + ObjKindOffset)} refcnt={*(ushort*)record} " +
                $"size/ent={*(ushort*)(record + ObjSizeOffset)} word@5={*(ushort*)(record + ObjClassnumOffset)} " +
                $"first={*(ushort*)order} last={*(ushort*)(order + 2)}";
        }

        /// <summary>Number of elements. For engine arrays the engine's own size counter is cross-checked against a sibling walk.</summary>
        public unsafe int Count
        {
            get
            {
                if (IsManaged)
                {
                    return _managedValues.Count;
                }

                int walked = 0;
                foreach (int slot in ChildSlots())
                {
                    int address = ChildAddress(slot);
                    if (*(byte*)(address + ChildTypeOffset) == 0)
                    {
                        continue; // empty slot — Keys/Values skip it too
                    }

                    walked++;
                }

                ushort engineSize = ReadU16(ObjectTable + (_varId * 8) + ObjSizeOffset);
                if (Kind == KindArray && walked != engineSize)
                {
                    throw new InvalidOperationException(
                        $"ScriptArray: engine size counter {engineSize} != walked {walked} for varId {_varId} — VM object is stale or corrupt.");
                }

                return walked;
            }
        }

        /// <summary>True when the array has no elements.</summary>
        public bool IsEmpty => Count == 0;

        /// <summary>
        /// The keys in engine order (oldest first). String keys decode to
        /// <see cref="string"/>, integer keys to <see cref="int"/>, entity keys
        /// to <see cref="Entity"/>.
        /// </summary>
        public unsafe IList<Parameter> Keys
        {
            get
            {
                if (IsManaged)
                {
                    return _managedKeys;
                }

                var keys = new List<Parameter>();
                foreach (int slot in ChildSlots())
                {
                    int address = ChildAddress(slot);
                    int type = *(byte*)(address + ChildTypeOffset);
                    if (type == 0)
                    {
                        continue;
                    }

                    int key24 = DecodeKey24(address);
                    keys.Add(DecodeKey(key24));
                }

                return keys;
            }
        }

        /// <summary>The values in engine order (oldest first). Slots of an unsupported type decode to null.</summary>
        public unsafe IList<Parameter> Values
        {
            get
            {
                if (IsManaged)
                {
                    return _managedValues;
                }

                var values = new List<Parameter>();
                foreach (int slot in ChildSlots())
                {
                    int address = ChildAddress(slot);
                    if (*(byte*)(address + ChildTypeOffset) == 0)
                    {
                        continue;
                    }

                    values.Add(ReadChildValue(slot));
                }

                return values;
            }
        }

        /// <summary>Value by key. Null when the key is absent or the value has an unsupported type.</summary>
        public unsafe Parameter this[Parameter key]
        {
            get
            {
                if (IsManaged)
                {
                    int index = IndexOfKey(_managedKeys, key);
                    return index < 0 ? null : _managedValues[index];
                }

                foreach (int slot in ChildSlots())
                {
                    int address = ChildAddress(slot);
                    if (*(byte*)(address + ChildTypeOffset) == 0)
                    {
                        continue;
                    }

                    Parameter slotKey = DecodeKey(DecodeKey24(address));
                    if (ParametersEqual(slotKey, key))
                    {
                        return ReadChildValue(slot);
                    }
                }

                return null;
            }
        }

        /// <summary>Value by integer key (GSC arrays are indexed by 0-based integer keys).</summary>
        public Parameter this[int key] => this[new Parameter(key)];

        /// <summary>Value by string key.</summary>
        public Parameter this[string key] => this[new Parameter(key)];

        /// <summary>
        /// Wraps the object held by the script-stack slot <paramref name="index"/>
        /// (8-byte slots: +0 raw variable id, +4 stack type). Null when the slot
        /// holds an entity or nothing array-like.
        /// </summary>
        internal static unsafe ScriptArray FromStackIndex(int index)
        {
            int varId = ReadStackObjectId(index);
            byte stackType = 0;
            string decision;
            if (varId < 0 || varId >= MaxVarId)
            {
                decision = "varId out of range";
            }
            else
            {
                int record = ObjectTable + (varId * 8);
                byte kind = *(byte*)(record + ObjKindOffset);
                stackType = *(byte*)(StackSlotAddress(index) + 4); // the stack slot type field read by GI_GetType
                if (kind != KindArray && kind != KindStruct)
                {
                    decision = $"kind {kind} not array/struct";
                }
                else
                {
                    decision = "accepted";
                    LastStackDiagnostic = $"idx={index} varId={varId} slotType={stackType} kind={kind}: accepted";
                    return new ScriptArray(varId, kind);
                }
            }

            LastStackDiagnostic = $"idx={index} varId={varId} slotType={stackType}: {decision}";
            return null;
        }

        /// <summary>Raw hexdump of the per-entity variable cache table — diagnostics.</summary>
        public static unsafe string DumpEntityVarCache(int fromEntNum, int toEntNum)
        {
            var sb = new StringBuilder();
            for (int entNum = fromEntNum; entNum <= toEntNum; entNum++)
            {
                int record = EntityVarCache + (entNum * 12);
                sb.Append($"ent[{entNum}]=").Append(*(ushort*)record).Append(",").Append(*(ushort*)(record + 2))
                  .Append(",").Append(*(ushort*)(record + 4)).Append(",").Append(*(ushort*)(record + 6))
                  .Append(",").Append(*(ushort*)(record + 8)).Append(",").Append(*(ushort*)(record + 10)).Append(" ");
            }

            return sb.ToString();
        }

        /// <summary>Scans varIds and reports kind/child counts/first string keys — finds live objects (level, clients) — diagnostics.</summary>
        public static unsafe string ScanVarIds(int fromVarId, int toVarId)
        {
            var sb = new StringBuilder();
            for (int varId = fromVarId; varId <= toVarId; varId++)
            {
                int record = ObjectTable + (varId * 8);
                byte kind = *(byte*)(record + ObjKindOffset);
                ushort first = *(ushort*)(FirstChildTable + (varId * 4));
                int pool = (varId & 1) * MaxChildSlot;
                int children = 0;
                var keys = new List<string>();
                ushort slot = first;
                for (int guard = 0; slot != 0 && guard < 400 && children < 6; guard++)
                {
                    int addr = ChildTable + ((slot + pool) * 16);
                    int key24 = (*(ushort*)(addr + ChildKeyHighOffset) << 8) | *(byte*)(addr + ChildKeyLowOffset);
                    if (key24 < KeyStringMax)
                    {
                        string name = ReadCanonicalString(key24);
                        if (!string.IsNullOrEmpty(name))
                        {
                            keys.Add(name);
                            children++;
                        }
                    }

                    slot = *(ushort*)(addr + ChildNextOffset);
                }

                if (kind != KindFreed && keys.Count > 0)
                {
                    sb.Append($"var{varId}:k{kind}:").Append(string.Join(",", keys)).Append(" ");
                }
            }

            return sb.Length == 0 ? "<no objects with string keys>" : sb.ToString();
        }
        /// <summary>Dumps the raw entity-variable state (cache, object record, child keys) — diagnostics.</summary>
        public static unsafe string DumpEntityFields(Entity entity)
        {
            if (entity == null || entity.EntRef < 0)
            {
                return "null entity";
            }

            int entNum = entity.EntRef & 0xFFFF;
            int classNum = (entity.EntRef >> 16) & 0xFFFF;
            int containerVarId = *(ushort*)(EntityVarCache + (entNum * 12));
            string container = containerVarId == 0 || containerVarId >= MaxVarId
                ? $"containerVarId={containerVarId} (cache empty/out of range)"
                : DumpVarFields(containerVarId);

            ScriptArray fields = FromEntity(entity);
            string resolved = fields == null
                ? "entity var <unresolved>"
                : "entity var=" + DumpVarFields(fields.VarId);

            return $"entNum={entNum} classNum={classNum} {container} | {resolved}";
        }

        /// <summary>Dumps the raw variable record and its child keys for an arbitrary varId — diagnostics.</summary>
        public static unsafe string DumpVarFields(int varId)
        {
            if (varId == 0 || varId >= MaxVarId)
            {
                return $"varId={varId} out of range";
            }

            int record = ObjectTable + (varId * 8);
            int order = FirstChildTable + (varId * 4);
            byte kind = *(byte*)(record + ObjKindOffset);
            ushort first = *(ushort*)order;
            ushort last = *(ushort*)(order + 2);
            int pool = (varId & 1) * MaxChildSlot;

            var sb = new StringBuilder();
            sb.Append($"varId={varId} kind={kind} refcnt={*(ushort*)record} size={*(ushort*)(record + ObjSizeOffset)} first={first} last={last}");

            // children are newest-first: enumerate oldest -> newest from the tail
            ushort slot = *(ushort*)(order + 2);
            var keys = new List<string>();
            for (int guard = 0; slot != 0 && guard < MaxSiblingWalk; guard++)
            {
                int addr = ChildTable + ((slot + pool) * 16);
                int type = *(byte*)(addr + ChildTypeOffset);
                int key24 = (*(ushort*)(addr + ChildKeyHighOffset) << 8) | *(byte*)(addr + ChildKeyLowOffset);
                int value = *(int*)(addr + ChildValueOffset);
                string keyName = key24 < KeyStringMax ? ReadCanonicalString(key24) : null;

                string valueText;
                switch (type)
                {
                    case 1:
                        valueText = value > 0 && value < MaxVarId
                            ? "obj:" + value.ToString("X") + "(k" + *(byte*)(ObjectTable + (value * 8) + ObjKindOffset) + ")"
                            : "obj:?";
                        break;
                    case 2:
                    case 3: valueText = "str:" + ReadCanonicalString(value); break;
                    case 4: valueText = "ptr:" + value.ToString("X"); break;
                    case 5: valueText = "f:" + (*(float*)(addr + ChildValueOffset)).ToString("0.##"); break;
                    case 6: valueText = value.ToString(); break;
                    default: valueText = "-"; break;
                }

                keys.Add($"{slot}:t{type}:k{key24:X}:{keyName ?? "?"}={valueText}");
                if (keys.Count >= 30)
                {
                    sb.Append(" ...");
                    break;
                }

                slot = *(ushort*)(addr + ChildNextOffset);
            }

            sb.Append(" children[").Append(keys.Count).Append("]=").Append(keys.Count == 0 ? "<none>" : string.Join("; ", keys));
            return sb.ToString();
        }

        /// <summary>Object-table kind byte: freed/recycled entry.</summary>
        internal const int KindFreed = 24;

        /// <summary>
        /// Wraps the GSC variable object of an entity: GetVariableForEntref
        /// keeps a per-entnum CONTAINER object (cache u16 @ 0x78D2A2 +
        /// entNum*12) whose child keyed (classNum - 0x800000) & 0xFFFFFF is
        /// the entity's own variable. Null when the entity has no script
        /// variable or the cache/container is stale.
        /// </summary>
        public static unsafe ScriptArray FromEntity(Entity entity)
        {
            if (entity == null || entity.EntRef < 0)
            {
                return null;
            }

            int entNum = entity.EntRef & 0xFFFF;
            int classNum = (entity.EntRef >> 16) & 0xFFFF;
            int containerVarId = *(ushort*)(EntityVarCache + (entNum * 12));
            if (containerVarId == 0 || containerVarId >= MaxVarId)
            {
                return null;
            }

            int containerRecord = ObjectTable + (containerVarId * 8);
            if (*(byte*)(containerRecord + ObjKindOffset) == KindFreed)
            {
                return null; // stale cache slot — the container was freed
            }

            // the entity's own variable is the container child keyed by the
            // class number (same key math as GetVariableForEntref @ 0x4DB467)
            int key = (classNum - 0x800000) & 0xFFFFFF;
            int pool = (containerVarId & 1) * MaxChildSlot;

            // children are newest-first: walk from the tail (last = oldest)
            // toward newer via the +14 link, same order as ChildSlots
            ushort slot = *(ushort*)(FirstChildTable + (containerVarId * 4) + 2);

            for (int guard = 0; slot != 0 && guard < MaxSiblingWalk; guard++)
            {
                int addr = ChildTable + ((slot + pool) * 16);
                int key24 = (*(ushort*)(addr + ChildKeyHighOffset) << 8) | *(byte*)(addr + ChildKeyLowOffset);
                if (key24 == key)
                {
                    if (*(byte*)(addr + ChildTypeOffset) != 1)
                    {
                        return null;
                    }

                    int varId = *(int*)(addr + ChildValueOffset);
                    if (varId == 0 || varId >= MaxVarId)
                    {
                        return null;
                    }

                    int varRecord = ObjectTable + (varId * 8);
                    byte varKind = *(byte*)(varRecord + ObjKindOffset);
                    if (varKind == KindFreed)
                    {
                        return null;
                    }

                    return new ScriptArray(varId, varKind);
                }

                slot = *(ushort*)(addr + ChildNextOffset);
            }

            return null;
        }

        /// <summary>Wraps an engine VM object by variable id; throws when the id is out of range or not an array/struct.</summary>
        internal static unsafe ScriptArray FromVarId(int varId)
        {
            if (varId < 0 || varId >= MaxVarId)
            {
                throw new ArgumentOutOfRangeException(nameof(varId), $"varId {varId} is outside the VM object table.");
            }

            byte kind = *(byte*)(ObjectTable + (varId * 8) + ObjKindOffset);
            if (kind != KindArray && kind != KindStruct)
            {
                throw new ArgumentException($"varId {varId} has kind {kind}, not an array/struct.");
            }

            return new ScriptArray(varId, kind);
        }

        /// <summary>Builds a C#-side array with automatic integer keys (result of StrTok, GetArrayKeys, ...).</summary>
        internal static ScriptArray CreateManaged(IList<Parameter> values)
        {
            var keys = new List<Parameter>(values.Count);
            var stored = new List<Parameter>(values.Count);
            for (int index = 0; index < values.Count; index++)
            {
                keys.Add(new Parameter(index));
                stored.Add(values[index]);
            }

            return new ScriptArray(keys, stored);
        }

        /// <summary>Builds a C#-side array from script values with automatic integer keys.</summary>
        public static ScriptArray FromValues(params Parameter[] values) =>
            CreateManaged(values);

        /// <summary>
        /// Materializes a live engine array into a managed copy — required for
        /// return values: the engine frees temp return objects on
        /// <c>Script_CleanReturnStack</c> (kind byte → 24), so a live wrap of a
        /// return value points at freed memory.
        /// </summary>
        internal ScriptArray Snapshot()
        {
            if (IsManaged)
            {
                return this;
            }

            IList<Parameter> keys = Keys;
            IList<Parameter> values = Values;
            var copied = new List<Parameter>(values.Count);
            for (int index = 0; index < values.Count; index++)
            {
                Parameter value = values[index];
                if (value != null && value.Type == VariableType.Array && value.InternalValue is ScriptArray nested)
                {
                    copied.Add(new Parameter(nested.Snapshot()));
                }
                else
                {
                    copied.Add(value);
                }
            }

            return new ScriptArray(new List<Parameter>(keys), copied);
        }

        /// <summary>
        /// Raw variable id of the object in the script-stack slot:
        /// *(int*)(*(int*)(TeknoMW3S.dll + 0x6F218) - index * 8).
        /// </summary>
        internal static unsafe int ReadStackObjectId(int index) =>
            *(int*)StackSlotAddress(index);

        /// <summary>Address of the 8-byte script-stack slot for <paramref name="index"/> (+0 value, +4 type).</summary>
        private static unsafe int StackSlotAddress(int index)
        {
            if (_moduleBase == 0)
            {
                _moduleBase = GameInterface.GetModuleHandle("TeknoMW3S.dll");
                if (_moduleBase == 0)
                {
                    throw new InvalidOperationException("TeknoMW3S.dll is not loaded.");
                }
            }

            // The stack base is re-read every call: the engine may reallocate
            // it between maps, and a single dereference is cheap.
            int stackBase = *(int*)(_moduleBase + StackBasePointerOffset);
            if (stackBase == 0)
            {
                throw new InvalidOperationException("Engine script stack is not initialized.");
            }

            return stackBase - (index * 8);
        }

        /// <inheritdoc />
        public override string ToString()
        {
            var builder = new StringBuilder();
            builder.Append(IsManaged ? "managed array" : (Kind == KindArray ? "array" : "struct"));
            builder.Append('(').Append(Count).Append(") { ");

            IList<Parameter> keys = Keys;
            IList<Parameter> values = Values;
            int shown = Math.Min(keys.Count, MaxDumpItems);
            for (int index = 0; index < shown; index++)
            {
                if (index > 0)
                {
                    builder.Append(", ");
                }

                builder.Append(keys[index]).Append(" = ").Append(values[index] == null ? "<unsupported>" : values[index].ToString());
            }

            if (keys.Count > shown)
            {
                builder.Append(", ...");
            }

            builder.Append(" }");
            return builder.ToString();
        }

        private IEnumerable<int> ChildSlots()
        {
            // The engine keeps the list newest-first: firstChild is the newest
            // child, lastChild the oldest. Array order (first inserted first)
            // therefore starts at the tail and walks the "newer" links.
            ushort slot = ReadU16(FirstChildTable + (_varId * 4) + 2);
            for (int guard = 0; slot != 0 && guard < MaxSiblingWalk; guard++)
            {
                yield return slot;
                slot = ReadU16(ChildAddress(slot) + ChildNextOffset);
            }
        }

        private int ChildAddress(int slot)
        {
            if (slot < 0 || slot >= MaxChildSlot)
            {
                throw new InvalidOperationException($"ScriptArray: child slot {slot} is out of range for varId {_varId}.");
            }

            return ChildTable + ((slot + ((_varId & 1) * MaxChildSlot)) * 16);
        }

        private unsafe Parameter ReadChildValue(int slot)
        {
            int address = ChildAddress(slot);
            int type = *(byte*)(address + ChildTypeOffset);
            int value = *(int*)(address + ChildValueOffset);

            switch (type)
            {
                case 1:
                    return ObjectFromVarId(value);
                case 2:
                case 3:
                    return new Parameter(ReadCanonicalString(value));
                case 4:
                    return ReadVector(value);
                case 5:
                    return new Parameter(*(float*)(address + ChildValueOffset));
                case 6:
                    return new Parameter(value);
                default:
                    return null;
            }
        }

        /// <summary>Entity or nested ScriptArray for a child of type 1; null for everything else.</summary>
        private static unsafe Parameter ObjectFromVarId(int varId)
        {
            if (varId < 0 || varId >= MaxVarId)
            {
                return null;
            }

            int record = ObjectTable + (varId * 8);
            byte kind = *(byte*)(record + ObjKindOffset);
            if (kind == KindEntity)
            {
                int entRef = *(ushort*)(record + ObjSizeOffset) | (*(ushort*)(record + ObjClassnumOffset) << 16);
                return new Parameter(Entity.GetEntity(entRef));
            }

            if (kind == KindArray || kind == KindStruct)
            {
                return new Parameter(new ScriptArray(varId, kind));
            }

            return null;
        }

        private static Parameter DecodeKey(int key24)
        {
            if (key24 < KeyStringMax)
            {
                return new Parameter(ReadCanonicalString(key24));
            }

            if (key24 < KeyEntityMax)
            {
                return ObjectFromVarId(key24 - 0x10000) ?? new Parameter(key24 - 0x10000);
            }

            return new Parameter(key24 - KeyIntBase);
        }

        private static unsafe int DecodeKey24(int address) =>
            (*(ushort*)(address + ChildKeyHighOffset) << 8) | *(byte*)(address + ChildKeyLowOffset);

        /// <summary>
        /// Canonical string by id from the string pool
        /// (chars live inline at base + id * 12 + 4).
        /// </summary>
        private static unsafe ushort ReadU16(int address) =>
            *(ushort*)address;

        private static unsafe string ReadCanonicalString(int stringId)
        {
            if (stringId < 0 || stringId >= MaxStringId)
            {
                return null;
            }

            int baseAddress = *(int*)StringPoolPointer;
            if (baseAddress == 0)
            {
                return null;
            }

            int chars = baseAddress + (stringId * 12) + 4;
            var buffer = new byte[MaxStringLength];
            int count = 0;
            for (; count < MaxStringLength; count++)
            {
                byte next = *(byte*)(chars + count);

                // a canonical string is printable ASCII: a control byte or a
                // non-ASCII byte means the entry is corrupt / unterminated —
                // stop the walk here instead of scanning off the pool
                if (next == 0 || next < 32 || next > 126)
                {
                    break;
                }

                buffer[count] = next;
            }

            return Encoding.ASCII.GetString(buffer, 0, count);
        }

        /// <summary>
        /// Vector values point into their own pool (x, y, z at the pointer,
        /// ref-count header at -4); best-effort read with a coarse sanity guard.
        /// </summary>
        private static unsafe Parameter ReadVector(int pointer)
        {
            if (pointer < 0x1000 || pointer >= 0x20000000)
            {
                return null;
            }

            return new Parameter(new Vector3(
                *(float*)pointer,
                *(float*)(pointer + 4),
                *(float*)(pointer + 8)));
        }

        private static int IndexOfKey(IList<Parameter> keys, Parameter key)
        {
            for (int index = 0; index < keys.Count; index++)
            {
                if (ParametersEqual(keys[index], key))
                {
                    return index;
                }
            }

            return -1;
        }

        private static bool ParametersEqual(Parameter left, Parameter right)
        {
            if (left == null || right == null || left.InternalValue == null || right.InternalValue == null)
            {
                return false;
            }

            return left.InternalValue.Equals(right.InternalValue);
        }
    }
}
