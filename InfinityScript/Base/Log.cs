namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Diagnostics;
    using System.Reflection;

    /// <summary>
    /// Central logging facade. Messages are dispatched to every registered
    /// <see cref="ILogListener"/>; listeners decide whether to also receive
    /// messages filtered out by the configured <see cref="LogLevel"/>.
    /// Must be initialized with <see cref="Initialize"/> before first use;
    /// it is set up by <see cref="SHManager"/> during server startup.
    /// </summary>
    public static class Log
    {
        private static List<ILogListener> _listeners;
        private static LogLevel _filter;

        /// <summary>
        /// Initializes the logging system. Existing listeners are discarded.
        /// </summary>
        /// <param name="filter">Levels that all listeners receive; levels outside
        /// the filter reach only listeners with <c>WantsFilteredMessages == false</c>.</param>
        public static void Initialize(LogLevel filter)
        {
            _listeners = new List<ILogListener>();
            _filter = filter;
        }

        /// <summary>Registers an additional listener.</summary>
        public static void AddListener(ILogListener listener) =>
            _listeners.Add(listener);

        public static void Debug(string message) =>
            Write(LogLevel.Debug, message);

        public static void Debug(string format, params object[] args) =>
            Debug(string.Format(format, args));

        public static void Info(string message) =>
            Write(LogLevel.Info, message);

        public static void Info(string format, params object[] args) =>
            Info(string.Format(format, args));

        public static void Warning(string message) =>
            Write(LogLevel.Warning, message);

        public static void Warning(string format, params object[] args) =>
            Warning(string.Format(format, args));

        public static void Error(string message) =>
            Write(LogLevel.Error, message);

        public static void Error(Exception e) =>
            Error(e.ToString());

        public static void Error(string format, params object[] args) =>
            Error(string.Format(format, args));

        public static void Critical(string message) =>
            Write(LogLevel.Critical, message);

        public static void Critical(string format, params object[] args) =>
            Critical(string.Format(format, args));

        public static void Write(LogLevel level, string message, params object[] args) =>
            Write(level, string.Format(message, args));

        /// <summary>
        /// Writes a message to all listeners that accept it. A listener receives
        /// the message when the level passes the configured filter, or when the
        /// listener opted into everything via <c>WantsFilteredMessages == false</c>.
        /// </summary>
        public static void Write(LogLevel level, string message)
        {
            if (_listeners == null)
            {
                // Log used before Initialize; nothing is configured, so drop the message.
                return;
            }

            bool passesFilter = (_filter & level) == level;
            string source = null;

            foreach (ILogListener listener in _listeners)
            {
                if (!passesFilter && listener.WantsFilteredMessages)
                {
                    continue;
                }

                // Resolved lazily on first delivery: walking the stack is not free,
                // and filtered-out messages must not pay for it.
                if (source == null)
                {
                    source = GetSource();
                }

                listener.LogMessage(source, message, level);
            }
        }

        private static string GetSource()
        {
            foreach (StackFrame frame in new StackTrace(2).GetFrames())
            {
                MethodBase method = frame.GetMethod();
                Type declaringType = method.DeclaringType;

                // Skip frames from the BCL and from Log itself, so callers see
                // their own type instead of logging infrastructure.
                if (declaringType.Assembly.GetName().Name != "System" && declaringType.Name != nameof(Log))
                {
                    string name = method.Name == ".ctor" ? declaringType.Name : method.Name;
                    return $"{declaringType.Name}::{name}";
                }
            }

            return string.Empty;
        }
    }
}
