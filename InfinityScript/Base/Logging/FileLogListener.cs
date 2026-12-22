namespace InfinityScript
{
    using System;
    using System.Globalization;
    using System.IO;

    /// <summary>
    /// Writes log messages to a plain-text file. Opens the file once at
    /// construction and keeps the <see cref="StreamWriter"/> open for the
    /// lifetime of the listener; each message is flushed immediately so the
    /// log stays readable while the server runs.
    /// </summary>
    public class FileLogListener : ILogListener, IDisposable
    {
        private readonly StreamWriter _writer;
        private bool _broken;

        /// <summary>
        /// Creates a listener writing to <paramref name="filename"/>. If the
        /// file cannot be opened (locked, invalid path, ...), the listener
        /// degrades to a no-op instead of crashing the server on every log
        /// line — file logging must never take the game process down.
        /// </summary>
        public FileLogListener(string filename, bool append)
        {
            try
            {
                _writer = new StreamWriter(filename, append);
            }
            catch
            {
                _writer = null;
            }
        }

        public bool WantsFilteredMessages { get; } = true;

        public void LogMessage(string source, string message, LogLevel level)
        {
            if (_writer == null || _broken)
            {
                return;
            }

            string origin = source == string.Empty ? string.Empty : $"[{source}]";
            try
            {
                _writer.WriteLine($"{DateTime.Now:yyyy-MM-dd HH:mm:ss} - {origin} - {level.ToString().ToUpperInvariant()}: {message}");
                _writer.Flush();
            }
            catch
            {
                // transient IO errors (locked file, full disk) must not crash
                // the server from inside the logging path — stop writing.
                _broken = true;
                try
                {
                    _writer.Dispose();
                }
                catch
                {
                }
            }
        }

        /// <inheritdoc />
        public void Dispose()
        {
            _writer?.Dispose();
        }
    }
}
