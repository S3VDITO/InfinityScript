namespace InfinityScript
{
    /// <summary>
    /// Writes log messages into the game's own console via the engine,
    /// so they show up in the server window and rcon output.
    /// </summary>
    public class GameLogListener : ILogListener
    {
        public bool WantsFilteredMessages { get; } = true;

        public void LogMessage(string source, string message, LogLevel level)
        {
            string origin = source == string.Empty ? string.Empty : $"[{source}] ";
            GameInterface.Print($"{origin}{message}\n");
        }
    }
}
