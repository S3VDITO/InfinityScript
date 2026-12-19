namespace InfinityScript
{
    using System;
    using System.Diagnostics;
    using System.IO;
    using System.Runtime.InteropServices;

    /// <summary>
    /// Loads custom (precompiled) GSC scripts into the IW5 script VM.
    ///
    /// How it works: at map load the engine fetches each script blob through
    /// DB_FindXAssetHeader (asset type 0x27 = scriptparsetree) from the call
    /// inside the script loader at iw5mp_server.exe+0xDE8D0. We retarget that
    /// single call to a managed cdecl hook; the hook serves blobs from
    /// custom_scripts/&lt;name&gt; when a compiled script file exists on disk,
    /// and forwards everything else to the original function.
    ///
    /// Script blobs must be compiled for IW5 (e.g. with xensik/gsc-tool).
    /// </summary>
    internal static unsafe class GscLoader
    {

        private static bool _installed;

        private static int _diagBudget = 40;


        /// <summary>Directory (relative to the server root) served by the hook.</summary>
        public static string ScriptsRoot { get; set; } = "custom_scripts";

        /// <summary>True once the engine call site has been retargeted.</summary>
        public static bool Installed => _installed;

        /// <summary>Installs the asset-fetch hook. Call once after IS startup.</summary>
        public static void Install()
        {
            if (_installed)
            {
                return;
            }

            try
            {
                // Early d3d9.dll proxy already installed the detours before Mono started.
                // Only fall back to the late helper when the proxy is absent.
                if (System.IO.File.Exists(Path.Combine(Environment.CurrentDirectory, "d3d9.dll")))
                {
                    _installed = true;
                    Log.Info("GscLoader: d3d9 proxy present, hooks already installed");
                    return;
                }

                Log.Info("GscLoader: Install() entered (native helper)");

                // The engine's script-VM thread is not attached to the Mono domain, so a
                // managed reverse-P/Invoke stub crashes in msvcrt on Mono 2.10.9. The detour
                // therefore lives in a tiny native DLL with no managed code on the hot path.
                string dll = Path.Combine(Environment.CurrentDirectory, "gsc_hook.dll");
                if (!File.Exists(dll))
                {
                    Log.Error("GscLoader: {0} not found - custom GSC loading disabled", dll);
                    return;
                }

                IntPtr hMod = LoadLibrary(dll);
                if (hMod == IntPtr.Zero)
                {
                    Log.Error("GscLoader: LoadLibrary failed ({0})", Marshal.GetLastWin32Error());
                    return;
                }

                IntPtr proc = GetProcAddress(hMod, "Install");
                if (proc == IntPtr.Zero)
                {
                    Log.Error("GscLoader: gsc_hook.dll has no Install export");
                    return;
                }

                string root = Path.GetFullPath(ScriptsRoot);
                Directory.CreateDirectory(root);
                string logPath = Path.Combine(Environment.CurrentDirectory, "gsc_hook.log");

                var install = (InstallDelegate)Marshal.GetDelegateForFunctionPointer(proc, typeof(InstallDelegate));
                int ok = install(root, logPath);
                _installed = ok != 0;
                Log.Info(_installed
                    ? "GscLoader: native hook installed (root={0})"
                    : "GscLoader: native hook refused - see gsc_hook.log", root);

            }
            catch (Exception ex)
            {
                Log.Error("GscLoader install failed: {0}", ex);
            }
        }

        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        private delegate int InstallDelegate(string root, string logPath);

        [DllImport("kernel32.dll", CharSet = CharSet.Ansi, SetLastError = true)]
        private static extern IntPtr LoadLibrary(string fileName);

        [DllImport("kernel32.dll", CharSet = CharSet.Ansi, SetLastError = true)]
        private static extern IntPtr GetProcAddress(IntPtr module, string procName);
    }
}
