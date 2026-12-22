namespace InfinityScript
{
    using System;
    using System.Runtime.InteropServices;

    /// <summary>
    /// Low-level GSC function invocation. Wraps the engine's script stack,
    /// which is a piece of shared mutable state: the entity reference for the
    /// next call (<c>_entRef</c>) is set by <see cref="SetEntRef"/> (usually
    /// from <c>GSCFunctions</c> wrappers), parameters are pushed onto the
    /// engine stack, and the result is read back into <c>_returnValue</c>.
    /// <para>
    /// The whole dance only works because the game executes everything on a
    /// single thread — there is deliberately no locking here.
    /// </para>
    /// </summary>
    internal static class Function
    {
        // Entity reference (or -1 for the level) the next Call is invoked on.
        // Reset to -1 after every call so a forgotten SetEntRef cannot reuse
        // a stale entity.
        private static int _entRef = -1;

        // Scr_AddUndefined (iw5mp_server.exe 1.4.382, cdecl): pushes the GSC
        // "undefined" value so null parameters keep their positional slot.
        private const int AddUndefinedRva = 0xDE300;
        private static int _addUndefinedAddress;
        private static AddUndefinedDelegate _addUndefined;

        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        private delegate void AddUndefinedDelegate();

        private static object _returnValue;

        /// <summary>Marks the next <see cref="Call"/> as an entity method on the given entity.</summary>
        internal static void SetEntRef(int entRef) => _entRef = entRef;

        internal static void Call(ScriptNames.FunctionList func, params Parameter[] parameters) =>
            CallRaw((uint)func, parameters);

        /// <summary>The untyped result of the last <see cref="Call"/>; null when the call returned nothing.</summary>
        internal static object GetReturns() => _returnValue;

        /// <summary>Interprets the last result as a GSC boolean (non-zero integer).</summary>
        internal static bool GetReturnsAsBool() =>
            Convert.ToInt32(_returnValue) > 0;

        internal static int GetReturnsAsInt() =>
            Convert.ToInt32(_returnValue);

        internal static float GetReturnsAsFloat() =>
            Convert.ToSingle(_returnValue);

        internal static string GetReturnsAsString() =>
            (string)_returnValue;

        internal static Vector3 GetReturnsAsVector3() =>
            (Vector3)_returnValue;

        internal static Entity GetReturnsAsEntity() =>
            (Entity)_returnValue;

        internal static ScriptArray GetReturnsAsScriptArray() =>
            _returnValue as ScriptArray;

        /// <summary>
        /// Reads one value from the engine's script stack. <paramref name="type"/>
        /// must be the value already reported by <c>GameInterface.Script_GetType</c>
        /// for the same index — it is not read again, because the type lookup
        /// and the value read must observe the same stack state.
        /// </summary>
        internal static object ReadStackValue(int index, VariableType type, bool snapshotArrays = false)
        {
            switch (type)
            {
                case VariableType.Entity:
                    // Stack type 1 covers every object — entity, array or
                    // struct. The kind byte in the engine's object table tells
                    // them apart; only entities become Entity wrappers.
                    ScriptArray array = ScriptArray.FromStackIndex(index);
                    if (array != null)
                    {
                        return snapshotArrays ? array.Snapshot() : array;
                    }

                    return Entity.GetEntity(GameInterface.Script_GetEntRef(index));
                case VariableType.String:
                case VariableType.IString:
                    return GameInterface.Script_GetString(index);
                case VariableType.Vector:
                    GameInterface.Script_GetVector(index, out Vector3 vector);
                    return vector;
                case VariableType.Float:
                    return GameInterface.Script_GetFloat(index);
                case VariableType.Integer:
                    return GameInterface.Script_GetInt(index);
                default:
                    return null;
            }
        }

        /// <summary>
        /// Reads the result left by the last <see cref="Call"/> from return-stack
        /// index 0. Returns null when the call produced no value. The caller is
        /// responsible for <c>GameInterface.Script_CleanReturnStack()</c> afterwards.
        /// </summary>
        internal static object ReadReturnValue()
        {
            if (GameInterface.Notify_NumArgs() != 1)
            {
                return null;
            }

            return ReadStackValue(0, GameInterface.Script_GetType(0), snapshotArrays: true);
        }

        /// <summary>Pushes the GSC <c>undefined</c> value onto the script stack.</summary>
        internal static void PushUndefined()
        {
            if (_addUndefined == null)
            {
                int exeBase = GameInterface.GetModuleHandle("iw5mp_server.exe");
                if (exeBase == 0)
                {
                    throw new InvalidOperationException("iw5mp_server.exe is not loaded.");
                }

                _addUndefinedAddress = exeBase + AddUndefinedRva - 0x400000;
                _addUndefined = (AddUndefinedDelegate)Marshal.GetDelegateForFunctionPointer(new IntPtr(_addUndefinedAddress), typeof(AddUndefinedDelegate));
            }

            _addUndefined();
        }

        private static void CallRaw(uint identifier, params Parameter[] parameters)
        {
            int pushed = 0;

            try
            {
                // GSC expects arguments right-to-left: push them in reverse order.
                // Null / untyped parameters push nothing (optional arguments) —
                // the pushed count is what the engine must see.
                for (int index = parameters.Length - 1; index >= 0; --index)
                {
                    Parameter parameter = parameters[index];
                    if (parameter == null || parameter.IsNull || parameter.Type == default)
                    {
                        // positional slot must stay occupied: push "undefined"
                        PushUndefined();
                        pushed++;
                        continue;
                    }

                    parameter.PushValue();
                    pushed++;
                }

                GameInterface.Script_Call((int)identifier, _entRef, pushed);
                SetEntRef(-1);
                _returnValue = ReadReturnValue();
                GameInterface.Script_CleanReturnStack();
            }
            catch
            {
                // A failed call must not leave stale interop state behind: the
                // next call would otherwise run against the previous entity and
                // the engine stack would keep the half-pushed arguments.
                SetEntRef(-1);
                GameInterface.Script_CleanReturnStack();
                _returnValue = null;
                throw;
            }
        }
    }
}
