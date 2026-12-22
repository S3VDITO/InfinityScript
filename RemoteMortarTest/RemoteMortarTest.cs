namespace RemoteMortarTest
{
    using System;
    using System.IO;
    using InfinityScript;

    /// <summary>
    /// Playable C# port of the stock MW3 killstreak GSC
    /// maps/mp/killstreaks/_remotemortar.gsc (decompiled from the Pluto IW5
    /// dump), camera modeled after the proven adv_predator recipe: the drone
    /// orbits the map's uav rig (linkto + tag offsets + yaw -90), the view
    /// links to the drone and is then setplayerangles-ed toward the rig so the
    /// ride starts looking down at the map; mouse steers from there. Say
    /// <c>!mortar</c> to ride, +attack fires guided mortar rounds at the
    /// bullettraced aim point, <c>!end</c> to leave. Log:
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
        private const int RideTimeoutMs = 180000;
        private const float OrbitHeight = 6300f;
        private const float OrbitDistance = 6100f;

        private Entity _drone;
        private Entity _target;
        private Entity _rider;
        private HudElem _overlay;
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

            Log("=== loaded v3 (say !mortar / !end) ===");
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

            // spawnremote: orbit position around the map's uav rig, yaw -90
            // (adv_predator recipe: rig tag origin + normalize(cos,sin,height) * 6100).
            Entity rig = GSCFunctions.GetEnt("uavrig", "targetname");
            Vector3 rigPos = rig == null ? Vector3.Zero : rig.Origin;
            Vector3 offset = new Vector3(OrbitDistance, 0, OrbitHeight);
            offset.Normalize();
            offset *= OrbitDistance;

            if (rig != null)
            {
                _drone = GSCFunctions.Spawn("script_model", rig.Origin);
                GSCFunctions.LinkTo(_drone, rig, "tag_origin", offset, new Vector3(0, -90, 10));
            }
            else
            {
                _drone = GSCFunctions.Spawn("script_model", rigPos + offset);
                _drone.Angles = new Vector3(0, -90, 10);
            }

            GSCFunctions.SetModel(_drone, "vehicle_predator_b");
            _target = GSCFunctions.Spawn("script_model", rigPos + offset);
            _ammo = MaxAmmo;
            _ticks = 0;
            _fires = 0;
            _lastFireTick = -FireCooldownTicks;
            _riding = true;
            Log("START rider=" + player.EntRef + " (" + player.Name + ") rig=" + (rig != null) + " drone@" + (rigPos + offset));

            // ride transition: black flash (fullscreen!), ac130 overlay
            HudElem black = HudElem.CreateIcon(player, "black", 640, 480);
            black.AlignX = HudElem.XAlignments.Left;
            black.AlignY = HudElem.YAlignments.Top;
            black.HorzAlign = HudElem.HorzAlignments.Fullscreen;
            black.VertAlign = HudElem.VertAlignments.Fullscreen;
            black.Sort = -10;
            black.Alpha = 1;
            black.FadeOverTime(1.0f);
            AfterDelay(1200, () => GSCFunctions.Delete(black.Entity));
            _overlay = HudElem.CreateIcon(player, "ac130_overlay_105mm", 640, 480);
            _overlay.AlignX = HudElem.XAlignments.Left;
            _overlay.AlignY = HudElem.YAlignments.Top;
            _overlay.HorzAlign = HudElem.HorzAlignments.Fullscreen;
            _overlay.VertAlign = HudElem.VertAlignments.Fullscreen;
            _overlay.Sort = -10;
            _overlay.Archived = true;

            player.GiveWeapon(RideWeapon);
            player.SwitchToWeapon(RideWeapon);
            player.PlayerLinkWeaponViewToDelta(_drone, "tag_player", 1.0f, 40, 40, 25, 40);

            // lookcenter: after the link settles, aim the view down at the rig
            AfterDelay(250, () =>
            {
                try
                {
                    _rider.SetPlayerAngles(GSCFunctions.VectorToAngles(rigPos - _rider.GetEye()));
                }
                catch (Exception ex)
                {
                    Log("lookcenter FAILED: " + ex.Message);
                }
            });

            player.DisableOffhandWeapons();
            player.DisableWeaponSwitch();
            player.ThermalVisionOn();
            player.ThermalVisionFOFOverlayOn();
            player.SetClientDvar("ui_reaper_ammoCount", _ammo);

            OnInterval(50, Tick);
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

            if (_overlay != null)
            {
                GSCFunctions.Delete(_overlay.Entity);
                _overlay = null;
            }

            GSCFunctions.Delete(_drone);
            GSCFunctions.Delete(_target);
            _rider.ThermalVisionOff();
            _rider.ThermalVisionFOFOverlayOff();
            _rider.EnableWeaponSwitch();
            _rider.EnableOffhandWeapons();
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
