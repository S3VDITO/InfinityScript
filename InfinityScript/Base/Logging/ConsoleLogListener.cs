namespace InfinityScript
{
    using System;

    /// <summary>
    /// Writes log messages to the standard process console. Not registered by
    /// <see cref="SHManager.Initialize"/> by default — add it manually via
    /// <see cref="Log.AddListener"/> when console output is wanted.
    /// </summary>
    public class ConsoleLogListener : ILogListener
    {
        public bool WantsFilteredMessages { get; } = true;

        public void LogMessage(string source, string message, LogLevel level) =>
            Console.WriteLine($"{(source == string.Empty ? string.Empty : $"[{source}]")} - {message}");
    }
}
