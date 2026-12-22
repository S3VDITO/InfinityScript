namespace InfinityScript
{
    using System.Runtime.CompilerServices;
    using System.Runtime.InteropServices;

    /// <summary>
    /// The only place that talks to the native engine. Every method here is a
    /// hard interop contract — either an export of TeknoMW3S.dll
    /// (<see cref="DllImportAttribute"/> with a fixed <c>EntryPoint</c>) or an
    /// internal call registered by the patched CLR host
    /// (<see cref="MethodImplOptions.InternalCall"/>). Names, signatures and
    /// calling conventions must not change.
    /// <para>Groups, in call order during a script invocation:
    /// push parameters → <see cref="Script_Call"/> → read results →
    /// <see cref="Script_CleanReturnStack"/>.</para>
    /// </summary>
    internal static class GameInterface
    {
        // ---- Script stack: pushing parameters ---------------------------------
        // Parameters are pushed in REVERSE order (last argument first) because
        // the GSC stack expects them right-to-left; see Function.CallRaw.
        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern void Script_PushString(string str);

        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_PushInt")]
        public static extern void Script_PushInt(int value);

        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_PushFloat")]
        public static extern void Script_PushFloat(float value);

        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_PushEntRef")]
        public static extern void Script_PushEntRef(int value);

        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_PushVector")]
        public static extern void Script_PushVector(float x, float y, float z);

        // ---- Script stack: invocation and result reading ----------------------

        /// <summary>
        /// Invokes a built-in GSC function (or entity method when
        /// <paramref name="entref"/> is a valid entity reference; -1 = level).
        /// The result, if any, lands on index 0 of the return stack.
        /// </summary>
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_Call")]
        public static extern void Script_Call(int functionID, int entref, int numParams);

        /// <summary>Returns the <see cref="VariableType"/> of the value at the given return-stack index.</summary>
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_GetType")]
        public static extern VariableType Script_GetType(int index);

        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern string Script_GetString(int index);

        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_GetInt")]
        public static extern int Script_GetInt(int index);

        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_GetFloat")]
        public static extern float Script_GetFloat(int index);

        /// <summary>Returns the entity reference of an entity result (combine with <see cref="Script_GetType"/> == Entity).</summary>
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_GetEntRef")]
        public static extern int Script_GetEntRef(int index);

        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_GetVector")]
        public static extern void Script_GetVector(int index, out Vector3 vector);

        /// <summary>Number of return values left by the last call (0 or 1).</summary>
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_NotifyNumArgs")]
        public static extern int Notify_NumArgs();

        /// <summary>Must be called after every finished invocation to reset the return stack.</summary>
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_CleanReturnStack")]
        public static extern void Script_CleanReturnStack();

        /// <summary>Makes a temporary (unregistered) entity reference usable as <paramref name="obj"/>'s self.</summary>
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_GetTempEntRef")]
        public static extern int Script_GetTempEntRef();

        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_GetObjectType")]
        public static extern int Script_GetObjectType(int obj);

        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_ToEntRef")]
        public static extern int Script_ToEntRef(int obj);

        // ---- Fields ------------------------------------------------------------

        /// <summary>Reads the entity VM variable <paramref name="field"/>; result lands on return-stack index 0.</summary>
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_GetField")]
        public static extern int Script_GetField(int entref, int field);

        /// <summary>Writes the value pushed last onto the script stack into entity VM variable <paramref name="field"/>.</summary>
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_SetField")]
        public static extern int Script_SetField(int entref, int field);

        // ---- Notifications -----------------------------------------------------

        /// <summary>Fires a notify on the level; parameters must be pushed in reverse order beforehand.</summary>
        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern void Script_NotifyLevel(string notify, int numArgs);

        /// <summary>Fires a notify on the entity <paramref name="entref"/>; parameters pushed in reverse order beforehand.</summary>
        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern void Script_NotifyNum(int entref, string notify, int numArgs);

        /// <summary>Notify type of the event currently being dispatched by the engine.</summary>
        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern string Notify_Type();

        // ---- Commands and console ----------------------------------------------
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_Cmd_Argc")]
        public static extern int Cmd_Argc();

        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern string Cmd_Argv(int arg);

        // ---- Process helpers ----------------------------------------------------

        /// <summary>Base address of a loaded module in this process (0 when not loaded).</summary>
        [DllImport("kernel32.dll", EntryPoint = "GetModuleHandleW", CharSet = CharSet.Unicode, ExactSpelling = true)]
        internal static extern int GetModuleHandle(string moduleName);

        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_Cmd_Argc_sv")]
        public static extern int Cmd_Argc_sv();

        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern string Cmd_Argv_sv(int arg);

        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern void Cbuf_AddText(string command);

        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern void Cmd_TokenizeString(string tokens);

        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_Cmd_EndTokenizedString")]
        public static extern void Cmd_EndTokenizedString();

        /// <summary>Prints a line into the server console window.</summary>
        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern void Print(string s);

        // ---- Server commands to clients -----------------------------------------

        /// <summary>Sends a server command to one client (entid, -1 = all); <paramref name="message"/> must end with "\n".</summary>
        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern void SV_GameSendServerCommand(int entid, int id, string message);

        // ---- Client info ---------------------------------------------------------
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_GetPing")]
        public static extern int GetPing(int entref);

        /// <summary>Client IP (high 32 bits) and port (low 32 bits) packed into one 64-bit value.</summary>
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_GetClientAddress")]
        public static extern long GetClientAddress(int entref);

        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern string GetEntrefHWID(int entid);

        // ---- Misc ----------------------------------------------------------------
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_SetDropItemEnabled")]
        public static extern bool SetDropItemEnabled(bool enabled);

        [MethodImpl(MethodImplOptions.InternalCall)]
        public static extern string Dvar_InfoString_Big(int flag);

        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_AddTestClient")]
        public static extern int AddTestClient();

        /// <summary>Shows <paramref name="error"/> to a client whose connection a script rejected.</summary>
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_SetConnectErrorMsg")]
        public static extern void SetConnectErrorMsg(string error);
    }
}
