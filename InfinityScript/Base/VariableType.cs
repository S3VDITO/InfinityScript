#pragma warning disable SA1300 // Element should begin with upper-case letter
#pragma warning disable SA1602 // Enumeration items should be documented

namespace InfinityScript
{
    public enum VariableType
    {
        Entity = 1,
        String = 2,
        IString = 3,
        Vector = 4,
        Float = 5,
        Integer = 6,

        /// <summary>
        /// Synthetic C#-side marker for <see cref="ScriptArray"/> values; the
        /// engine never reports this code from the script stack.
        /// </summary>
        Array = 7,
    }
}
