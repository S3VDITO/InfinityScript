namespace RemoteMortarTest
{
    using System;
    using System.IO;
    using InfinityScript;

    /// <summary>
    /// C# port of the stock MW3 killstreak GSC maps/mp/killstreaks/_remotemortar.gsc
    /// (decompiled from the Pluto IW5 dump with gsc-tool), reduced to the parts
    /// that exercise the new InfinityScript APIs:
    ///   - drone model spawn + SetModel (spawnremote)
    ///   - laser targeting loop via GSCFunctions.BulletTrace -> ScriptArray,
    ///     target moved to trace["position"] (remotetargeting)
    ///   - firing MagicBullet at the traced point (remotefiring)
    /// Auto-triggers on the first bot that connects (EntRef &lt; 10), 5 rounds,
    /// then cleans up. Log: scripts\remotemortar_test.log.
    /// </summary>
    public class RemoteMortarTest : BaseScript
    {
        private const string LogPath = @"C:\Games\Call of Duty - Modern Warfare 3\scripts\remotemortar_test.log";
        private const string MissileWeapon = "remote_mortar_missile_mp";
        private const int MaxRounds = 5;
        private const int FireIntervalTicks = 60; // 3 s at 50 ms, mirrors the GSC cooldown
        private const int LogEveryTicks = 20;     // 1 s
        private const int StartDelayMs = 15000;   // let the bots spawn and aim

        private static bool _triggerArmed = true;

        private Entity _drone;
        private Entity _target;
        private Entity _rider;
        private int _rounds;
        private int _ticks;
        private int _traceHits;
        private int _fires;
        private bool _riding;

        public RemoteMortarTest()
        {
            PlayerConnected += OnPlayerConnected;
        }

        private void OnPlayerConnected(Entity player)
        {
            if (!_triggerArmed || player.EntRef < 0 || player.EntRef >= 10)
            {
                return;
            }

            _triggerArmed = false;
            Log("=== bot candidate entRef=" + player.EntRef + " name=" + player.Name + " ===");
            AfterDelay(StartDelayMs, () => StartRide(player));
        }

        private void StartRide(Entity player)
        {
            try
            {
                _rider = player;
                Vector3 dronePos = player.Origin + new Vector3(0, 0, 2000);
                _drone = GSCFunctions.Spawn("script_model", dronePos);
                GSCFunctions.SetModel(_drone, "vehicle_predator_b");
                _target = GSCFunctions.Spawn("script_model", dronePos);
                _rounds = MaxRounds;
                _riding = true;
                Log("START rider=" + player.EntRef + " drone@" + dronePos + " (spawned " + (_drone != null) + ")");
                OnInterval(50, TargetingTick);
            }
            catch (Exception ex)
            {
                Log("START FAILED: " + ex);
            }
        }

        private bool TargetingTick()
        {
            if (!_riding)
            {
                return false;
            }

            _ticks++;

            try
            {
                // remotetargeting: eye + forward * 15000 -> bullettrace -> laser target
                Vector3 eye = _rider.GetEye();
                Vector3 forward = GSCFunctions.AnglesToForward(_rider.Angles);
                Vector3 end = eye + (forward * 15000);
                ScriptArray trace = GSCFunctions.BulletTrace(eye, end, false, Entity.Level);
                Parameter position = trace["position"];

                if (position != null && position.Type == VariableType.Vector)
                {
                    _target.Origin = position.As<Vector3>();
                    _traceHits++;
                }

                if (_ticks % LogEveryTicks == 0)
                {
                    Log("tick " + _ticks + " keys=[" + string.Join(",", trace.Keys) + "] pos=" +
                        (position == null ? "<null>" : position.ToString()) + " hits=" + _traceHits + "/" + _ticks);
                }

                if (_ticks % FireIntervalTicks == 0 && _rounds > 0)
                {
                    FireRound();
                }

                if (_rounds == 0 && _fires > 0 && _ticks % FireIntervalTicks == FireIntervalTicks / 2)
                {
                    EndRide();
                    return false;
                }
            }
            catch (Exception ex)
            {
                Log("tick " + _ticks + " FAILED: " + ex.Message);
            }

            return true;
        }

        private void FireRound()
        {
            _rounds--;

            Vector3 eye = _rider.GetEye();
            Vector3 angles = _rider.Angles;
            Vector3 forward = GSCFunctions.AnglesToForward(angles);
            Vector3 right = GSCFunctions.AnglesToRight(angles);
            Vector3 from = eye + (forward * 100) + (right * -100);
            Vector3 to = _target.Origin;

            Entity missile = GSCFunctions.MagicBullet(MissileWeapon, from, to, _rider);
            GSCFunctions.Earthquake(0.3f, 0.5f, eye, 256);
            _fires++;
            Log("FIRE " + _fires + "/" + MaxRounds + " from=" + from + " to=" + to +
                " missile=" + (missile == null ? "<null>" : missile.EntRef.ToString()));
        }

        private void EndRide()
        {
            _riding = false;
            Log("END ride: ticks=" + _ticks + " traceHits=" + _traceHits + " fired=" + _fires);
            GSCFunctions.Delete(_drone);
            GSCFunctions.Delete(_target);
            Log("=== done ===");
        }

        private static void Log(string line)
        {
            File.AppendAllText(LogPath, DateTime.Now.ToString("HH:mm:ss") + " " + line + Environment.NewLine);
        }
    }
}
