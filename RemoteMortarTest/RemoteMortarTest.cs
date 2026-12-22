namespace RemoteMortarTest
{
    using System;
    using System.IO;
    using InfinityScript;

    /// <summary>
    /// Playable C# port of the stock MW3 killstreak GSC
    /// maps/mp/killstreaks/_remotemortar.gsc (decompiled from the Pluto IW5
    /// dump). Say <c>!mortar</c> to ride the reaper drone: the view links to
    /// the drone, thermal turns on, +attack fires guided mortar rounds at the
    /// bullettraced aim point (ScriptArray read). Say <c>!end</c> to leave.
    /// 14 rounds, 3 s cooldown, 2 minute timeout. Log:
    /// scripts\remotemortar_test.log.
    /// </summary>
    public class RemoteMortarTest : BaseScript
    {
        private const string LogPath = @"C:\Games\Call of Duty - Modern Warfare 3\scripts\remotemortar_test.log";
        private const string MissileWeapon = "remote_mortar_missile_mp";
        private const string RideWeapon = "mortar_remote_mp";
        private const string ZoomWeapon = "mortar_remote_zoom_mp";
        private const int MaxAmmo = 14;
        private const int FireCooldownTicks = 60; // 3 s at 50 ms, mirrors the GSC cooldown
        private const int RideTimeoutMs = 120000;

        private Entity _drone;
        private Entity _target;
        private Entity _rider;
        private string _restoreWeapon;
        private int _ammo;
        private int _ticks;
        private int _lastFireTick;
        private int _fires;
        private bool _riding;

        public RemoteMortarTest()
        {
            GSCFunctions.PreCacheItem(MissileWeapon);
            GSCFunctions.PreCacheItem(RideWeapon);
            GSCFunctions.PreCacheItem(ZoomWeapon);

            // Leave the ride when the rider dies or disconnects.
            Notifiable.Notified += (entRef, notify, parameters) =>
            {
                if (_riding && _rider != null && entRef == _rider.EntRef && (notify == "death" || notify == "disconnect"))
                {
                    Log("rider " + notify + " — ending ride");
                    EndRide();
                }
            };

            Log("=== loaded (say !mortar / !end) ===");
        }

        public override EventEat OnSay2(Entity player, string name, string message)
        {
            if (message == "!mortar")
            {
                if (!_riding)
                {
                    try
                    {
                        StartRide(player);
                    }
                    catch (Exception ex)
                    {
                        Log("START FAILED: " + ex);
                    }
                }

                return EventEat.EatGame;
            }

            if (message == "!end" && _riding)
            {
                EndRide();
                return EventEat.EatGame;
            }

            return EventEat.EatNone;
        }

        private void StartRide(Entity player)
        {
            _rider = player;
            _restoreWeapon = player.GetCurrentWeapon();
            Vector3 dronePos = player.Origin + new Vector3(0, 0, 2200);
            _drone = GSCFunctions.Spawn("script_model", dronePos);
            GSCFunctions.SetModel(_drone, "vehicle_predator_b");
            _target = GSCFunctions.Spawn("script_model", dronePos);
            _ammo = MaxAmmo;
            _ticks = 0;
            _fires = 0;
            _lastFireTick = -FireCooldownTicks;
            _riding = true;

            player.GiveWeapon(RideWeapon);
            player.SwitchToWeapon(RideWeapon);
            player.PlayerLinkWeaponViewToDelta(_drone, "tag_player", 1.0f, 40, 40, 25, 40);
            player.ThermalVisionOn();
            player.ThermalVisionFOFOverlayOn();
            player.DisableWeaponSwitch();
            player.SetClientDvar("ui_reaper_ammoCount", _ammo);

            OnInterval(50, Tick);
            Log("START rider=" + player.EntRef + " (" + player.Name + ") drone@" + dronePos);
        }

        private bool Tick()
        {
            if (!_riding || _rider == null)
            {
                return false;
            }

            _ticks++;

            try
            {
                // remotetargeting: laser point follows the bullettraced aim position.
                Vector3 eye = _rider.GetEye();
                Vector3 forward = GSCFunctions.AnglesToForward(_rider.Angles);
                ScriptArray trace = GSCFunctions.BulletTrace(eye, eye + (forward * 15000), false, Entity.Level);
                Parameter position = trace["position"];
                if (position != null && position.Type == VariableType.Vector)
                {
                    _target.Origin = position.As<Vector3>();
                }

                if (_ticks % 40 == 0)
                {
                    Log("tick " + _ticks + " keys=[" + string.Join(",", trace.Keys) + "] pos=" +
                        (position == null ? "<null>" : position.ToString()));
                }

                if (_ammo > 0 && _rider.AttackButtonPressed() && _ticks - _lastFireTick >= FireCooldownTicks)
                {
                    FireRound();
                }

                if (_ammo == 0 && _fires > 0 && _ticks - _lastFireTick >= FireCooldownTicks)
                {
                    Log("out of ammo — ending ride");
                    EndRide();
                    return false;
                }

                if (_ticks * 50 > RideTimeoutMs)
                {
                    Log("timeout — ending ride");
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
            _ammo--;
            _lastFireTick = _ticks;

            Vector3 eye = _rider.GetEye();
            Vector3 angles = _rider.Angles;
            Vector3 from = eye + (GSCFunctions.AnglesToForward(angles) * 100) + (GSCFunctions.AnglesToRight(angles) * -100);
            Vector3 to = _target.Origin;

            Entity missile = GSCFunctions.MagicBullet(MissileWeapon, from, to, _rider);
            GSCFunctions.Earthquake(0.3f, 0.5f, eye, 256);
            _rider.PlayLocalSound("reaper_fire");
            _rider.SetClientDvar("ui_reaper_ammoCount", _ammo);
            _fires++;
            Log("FIRE " + _fires + "/" + MaxAmmo + " to=" + to +
                " missile=" + (missile == null ? "<null>" : missile.EntRef.ToString()));
        }

        private void EndRide()
        {
            if (!_riding)
            {
                return;
            }

            _riding = false;
            Log("END: ticks=" + _ticks + " fired=" + _fires);
            GSCFunctions.Delete(_drone);
            GSCFunctions.Delete(_target);
            _rider.ThermalVisionOff();
            _rider.ThermalVisionFOFOverlayOff();
            _rider.EnableWeaponSwitch();
            _rider.SetClientDvar("ui_reaper_targetDistance", -1);
            _rider.TakeWeapon(RideWeapon);
            _rider.TakeWeapon(ZoomWeapon);
            _rider.SwitchToWeapon(_restoreWeapon);
        }

        private static void Log(string line)
        {
            File.AppendAllText(LogPath, DateTime.Now.ToString("HH:mm:ss") + " " + line + Environment.NewLine);
        }
    }
}
