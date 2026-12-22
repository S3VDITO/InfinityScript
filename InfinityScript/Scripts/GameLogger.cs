namespace InfinityScript
{
    using System;
    using System.IO;

    /// <summary>
    /// Writes the classic CoD games_mp.log format (J/Q/D/K lines) into
    /// scripts/&lt;g_log&gt;. Heavy initialization is deferred to
    /// <see cref="OnStartGameType"/>: script constructors run while the
    /// engine's script VM is still being set up, so calling back into it
    /// (GetDvar) from a constructor is not safe — the gametype start is
    /// the first point where the VM is live.
    /// </summary>
    public class GameLogger : BaseScript
    {
        private static string _logPathName;
        private static Stream _fileStream;
        private static StreamWriter _writer;
        private static DateTime _startTime;

        public GameLogger()
        {
            // Subscription only; file and header setup happen in OnStartGameType.
            PlayerConnected += player => Write("J;{0};{1};{2}", player.HWID, player.EntRef, player.Name);
        }

        public override void OnStartGameType()
        {
            try
            {
                Initialize();
            }
            catch (Exception ex)
            {
                // Logging must never take the server down.
                Log.Error("GameLogger failed to initialize: {0}", ex);
                return;
            }

            Write("------------------------------------------------------------");
            Write("InitGame: {0}", (object)GameInterface.Dvar_InfoString_Big(1024));
        }

        private static void Initialize()
        {
            // a new map rotation reopens the log — release the previous handles
            // first or one FileStream leaks per rotation
            _writer?.Dispose();
            _writer = null;
            _fileStream?.Dispose();
            _fileStream = null;

            _logPathName = $"scripts/{GSCFunctions.GetDvar("g_log").Replace("/", string.Empty).Replace("\\", string.Empty)}";
            _fileStream = File.Open(_logPathName, FileMode.Append, FileAccess.Write, FileShare.ReadWrite);
            _writer = new StreamWriter(_fileStream);
            _startTime = DateTime.Now;
        }

        public static void Write(string format, params object[] args)
        {
            if (_writer == null)
            {
                return;
            }

            try
            {
                _writer.Write(FormatTime(DateTime.Now - _startTime));
                _writer.Write(" ");
                _writer.WriteLine(string.Format(format, args));
                _writer.Flush();
            }
            catch
            {
                // a locked or full log must never take the server down — stop
                // writing to it and keep running
                _writer = null;
            }
        }

        public override void OnExitLevel() =>
            Write("OnExitLevel: executed");

        public override void OnPlayerDisconnect(Entity player) =>
            Write("Q;{0};{1};{2}", player.HWID, player.EntRef, player.Name);

        public override void OnPlayerDamage(Entity player, Entity inflictor, Entity attacker, int damage, int dFlags, string mod, string weapon, Vector3 point, Vector3 dir, string hitLoc) =>
            Write("D;{0};{1};{2};{3};{4};{5}", GetDamageDetails(player), GetDamageDetails(attacker), weapon, damage, mod, hitLoc);

        public override void OnPlayerKilled(Entity player, Entity inflictor, Entity attacker, int damage, string mod, string weapon, Vector3 dir, string hitLoc)
            => Write("K;{0};{1};{2};{3};{4};{5}", GetDamageDetails(player), GetDamageDetails(attacker), weapon, damage, mod, hitLoc);

        public override void OnSay(Entity player, string name, string message)
        {
            if (message.StartsWith("/"))
            {
                message = message.Substring(1);
            }

            Write("say;{0};{1};{2};{3}", player.HWID, player.EntRef, name, message);
        }

        private static string FormatTime(TimeSpan duration)
        {
            int totalSeconds = (int)duration.TotalSeconds;
            return string.Format("{0}:{1}", totalSeconds / 60, (totalSeconds % 60).ToString().PadLeft(2, '0')).PadLeft(6, ' ');
        }

        private string GetDamageDetails(Entity player)
        {
            if (player == null || !player.IsPlayer)
            {
                return ";-1;world;world";
            }

            return string.Format("{0};{1};{2};{3}", player.HWID, player.EntRef, player.SessionTeam, player.Name);
        }
    }
}
