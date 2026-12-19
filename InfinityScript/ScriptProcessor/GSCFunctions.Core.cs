namespace InfinityScript
{
    using System;

    /// <summary>
    /// Typed C# wrappers over the MW3 GSC built-in functions (the opcode
    /// table lives in <see cref="ScriptNames.FunctionList"/>). Every wrapper
    /// follows one pattern: mark the receiver entity with
    /// <see cref="Function.SetEntRef"/> for entity methods, push arguments,
    /// <see cref="Function.Call"/>, then read the typed result.
    /// <para>
    /// The parts of this partial class are grouped by category
    /// (Animation, Player, Damage, ...) and their method names mirror the
    /// lowercase GSC function names; extension methods on
    /// <see cref="Entity"/> and <see cref="HudElem"/> are engine entity
    /// methods. Optional arguments map to engine-side default overloads —
    /// omitting them changes which engine overload runs, so wrapper
    /// signatures are part of the public scripting API and must not change.
    /// </para>
    /// </summary>
    public static partial class GSCFunctions
    {
        /// <summary>Wraps an optional vector argument; null selects the engine's shorter overload.</summary>
        private static Parameter Optional(Vector3? value) => value.HasValue ? (Parameter)value.Value : null;

        /// <summary>Wraps an optional integer argument; null selects the engine's shorter overload.</summary>
        private static Parameter Optional(int? value) => value.HasValue ? (Parameter)value.Value : null;
    }
}
