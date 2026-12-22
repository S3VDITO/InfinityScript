namespace InfinityScript
{
    using System;
    using System.Collections.Generic;

    /// <summary>
    /// Registry of all loaded <see cref="BaseScript"/> instances and the fan-out
    /// helper for broadcasting engine events to them. The list is only touched
    /// from the game's main thread (load time and the per-frame pump), so no
    /// locking is needed.
    /// </summary>
    internal static class ScriptProcessor
    {
        internal static readonly List<BaseScript> Scripts = new List<BaseScript>();

        /// <summary>
        /// Registers a script instance. Scripts reload on every map change — an
        /// instance of the same concrete type replaces the previous one so
        /// event hooks do not double up across rotations.
        /// </summary>
        public static void AddScript(BaseScript script)
        {
            Scripts.RemoveAll(old => old.GetType() == script.GetType());
            Scripts.Add(script);
        }

        /// <summary>
        /// Invokes <paramref name="cb"/> on every loaded script. One failing
        /// script must not break the frame for the others: exceptions are
        /// logged and swallowed, and the snapshot protects the iteration from
        /// scripts adding/removing themselves mid-loop.
        /// </summary>
        public static void RunAll(Action<BaseScript> cb)
        {
            foreach (BaseScript script in Scripts.ToArray())
            {
                try
                {
                    cb(script);
                }
                catch (Exception ex)
                {
                    Log.Error($"Exception during RunAll call: {ex}");
                }
            }
        }
    }
}
