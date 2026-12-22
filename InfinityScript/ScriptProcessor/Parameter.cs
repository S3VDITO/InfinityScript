namespace InfinityScript
{
    using System;

    /// <summary>
    /// One value on the GSC script stack: a typed wrapper around whatever a
    /// built-in function takes or returns. Parameters are usually created via
    /// the implicit conversions (any <c>string</c>, <c>int</c>, <c>float</c>,
    /// <c>bool</c>, <see cref="Vector3"/>, <see cref="Entity"/> or
    /// <see cref="HudElem"/> converts automatically) and read back via the
    /// explicit conversions or <see cref="As{T}"/>.
    /// </summary>
    public class Parameter
    {
        public Parameter(string v)
        {
            Type = VariableType.String;
            InternalValue = v;
        }

        public Parameter(int v)
        {
            Type = VariableType.Integer;
            InternalValue = v;
        }

        public Parameter(float v)
        {
            Type = VariableType.Float;
            InternalValue = v;
        }

        public Parameter(Vector3 v)
        {
            Type = VariableType.Vector;
            InternalValue = v;
        }

        public Parameter(Entity v)
        {
            Type = VariableType.Entity;
            InternalValue = v;
        }

        /// <summary>A HudElem travels the script stack as its backing entity.</summary>
        public Parameter(HudElem v)
        {
            Type = VariableType.Entity;
            InternalValue = v;
        }

        /// <summary>A ScriptArray is a read-only view of a GSC array/struct value.</summary>
        public Parameter(ScriptArray v)
        {
            Type = VariableType.Array;
            InternalValue = v;
        }

        /// <summary>
        /// Wraps an arbitrary object. The script-stack type is inferred from
        /// the runtime type for the known value types; anything else becomes
        /// an untyped parameter that <see cref="PushValue"/> skips silently.
        /// </summary>
        public Parameter(object v)
        {
            InternalValue = v;
            Type = InferType(v);
        }

        internal Parameter(VariableType type, object value)
        {
            Type = type;
            InternalValue = value;
        }

        /// <summary>The GSC variable type used when this parameter is pushed onto the script stack.</summary>
        public VariableType Type { get; }

        /// <summary>True when the parameter carries no value at all.</summary>
        public bool IsNull => InternalValue == null;

        internal object InternalValue { get; }

        public static explicit operator int(Parameter p) =>
            Convert.ToInt32(p.InternalValue);

        /// <summary>GSC booleans are integers: anything non-zero is true.</summary>
        public static explicit operator bool(Parameter p) =>
            Convert.ToInt32(p.InternalValue) > 0;

        public static explicit operator float(Parameter p) =>
            Convert.ToSingle(p.InternalValue);

        public static explicit operator string(Parameter p) =>
            Convert.ToString(p.InternalValue);

        public static explicit operator Entity(Parameter p) =>
            (Entity)p.InternalValue;

        public static explicit operator HudElem(Parameter p) =>
            (HudElem)p.InternalValue;

        public static explicit operator ScriptArray(Parameter p) =>
            (ScriptArray)p.InternalValue;

        public static implicit operator Parameter(string v) =>
            new Parameter(v);

        public static implicit operator Parameter(int v) =>
            new Parameter(v);

        public static implicit operator Parameter(float v) =>
            new Parameter(v);

        public static implicit operator Parameter(Vector3 v) =>
            new Parameter(v);

        public static implicit operator Parameter(Entity v) =>
            new Parameter(v);

        public static implicit operator Parameter(HudElem v) =>
            new Parameter(v);

        public static implicit operator Parameter(ScriptArray v) =>
            new Parameter(v);

        public static implicit operator Parameter(bool v) =>
            new Parameter(v ? 1 : 0);

        /// <summary>
        /// Converts the stored value to <typeparamref name="T"/>. Values that
        /// already are of the target type are returned as-is; everything else
        /// goes through <see cref="Convert.ChangeType"/> (numeric and string
        /// conversions).
        /// </summary>
        public T As<T>()
        {
            if (InternalValue is T typed)
            {
                return typed;
            }

            if (InternalValue == null)
            {
                return default;
            }

            return (T)Convert.ChangeType(InternalValue, typeof(T));
        }

        public override string ToString() =>
            InternalValue?.ToString() ?? string.Empty;

        /// <summary>
        /// Pushes all parameters onto the engine's script stack in reverse order
        /// (GSC expects arguments right-to-left). Shared by Entity.Notify and
        /// BaseScript.Notify. Returns the number of parameters actually pushed —
        /// null / untyped parameters push nothing and must not be counted, or
        /// GSC handlers would read shifted arguments.
        /// </summary>
        internal static int PushReversed(Parameter[] parameters)
        {
            int pushed = 0;
            for (int index = parameters.Length - 1; index >= 0; --index)
            {
                Parameter parameter = parameters[index];
                if (parameter == null || parameter.IsNull || parameter.Type == default)
                {
                    // keeps the positional slot occupied with GSC "undefined"
                    Function.PushUndefined();
                    pushed++;
                    continue;
                }

                parameter.PushValue();
                pushed++;
            }

            return pushed;
        }

        /// <summary>
        /// Pushes this parameter onto the engine's script stack. Untyped
        /// parameters (created from an unknown object) push nothing and leave
        /// the stack untouched — callers must not rely on them.
        /// </summary>
        internal void PushValue()
        {
            switch (Type)
            {
                case VariableType.Entity:
                    // HudElem is not an Entity; it wraps one. A wrapper without
                    // a backing entity (UIParent) pushes "undefined" so the
                    // argument keeps its positional slot.
                    Entity entity = InternalValue is HudElem hudElem ? hudElem.Entity : (Entity)InternalValue;
                    if (entity == null)
                    {
                        Function.PushUndefined();
                        break;
                    }

                    GameInterface.Script_PushEntRef(entity.EntRef);
                    break;
                case VariableType.String:
                case VariableType.IString:
                    GameInterface.Script_PushString(Convert.ToString(InternalValue));
                    break;
                case VariableType.Vector:
                    Vector3 vector = (Vector3)InternalValue;
                    GameInterface.Script_PushVector(vector.X, vector.Y, vector.Z);
                    break;
                case VariableType.Float:
                    GameInterface.Script_PushFloat(Convert.ToSingle(InternalValue));
                    break;
                case VariableType.Integer:
                    GameInterface.Script_PushInt(Convert.ToInt32(InternalValue));
                    break;
                case VariableType.Array:
                    throw new NotSupportedException(
                        "ScriptArray values are read-only in this build and cannot be pushed onto the GSC stack.");
            }
        }

        private static VariableType InferType(object value)
        {
            if (value is string)
            {
                return VariableType.String;
            }

            if (value is int || value is bool)
            {
                // bool maps to Integer, mirroring the implicit conversion.
                return VariableType.Integer;
            }

            if (value is float)
            {
                return VariableType.Float;
            }

            if (value is Vector3)
            {
                return VariableType.Vector;
            }

            if (value is Entity || value is HudElem)
            {
                return VariableType.Entity;
            }

            if (value is ScriptArray)
            {
                return VariableType.Array;
            }

            // Not a known script-stack type; PushValue will skip it.
            return default(VariableType);
        }
    }
}
