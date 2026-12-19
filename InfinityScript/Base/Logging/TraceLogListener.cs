namespace InfinityScript
{
    using System.Diagnostics;

    /// <summary>
    /// Forwards log messages to <see cref="Trace"/> (System.Diagnostics),
    /// so they can be captured by debuggers and trace listeners. Receives
    /// every message regardless of the active level filter.
    /// </summary>
    public class TraceLogListener : ILogListener
    {
        public bool WantsFilteredMessages { get; } = false;

        public void LogMessage(string source, string message, LogLevel level) =>
            Trace.WriteLine($"[{source}] {message}");
    }
}
