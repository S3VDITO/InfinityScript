namespace InfinityScript
{
    /// <summary>
    /// A destination for log messages produced by <see cref="Log"/>.
    /// Implementations must be cheap and never throw: logging happens on
    /// the game's main thread, and a failing listener would kill the frame.
    /// </summary>
    public interface ILogListener
    {
        /// <summary>
        /// Gets a value indicating whether the listener wants to receive only
        /// messages that pass the <see cref="Log"/> level filter. Return
        /// <c>false</c> to receive every message unconditionally.
        /// </summary>
        bool WantsFilteredMessages { get; }

        /// <summary>Writes one message. Called on the game thread.</summary>
        /// <param name="source">Caller type and method, e.g. <c>MyScript::OnSay</c>; may be empty.</param>
        /// <param name="message">The formatted message text.</param>
        /// <param name="level">Severity of the message.</param>
        void LogMessage(string source, string message, LogLevel level);
    }
}
