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
        private const string MissileModel = "vehicle_uav_static_mp";
        private const string RideWeapon = "mortar_remote_mp";
        private const string ZoomWeapon = "mortar_remote_zoom_mp";
        private const int MaxAmmo = 14;
        private const int FireCooldownTicks = 60; // 3 s at 50 ms, mirrors the GSC cooldown
        private const int RideTimeoutMs = 180000;
        private const float OrbitHeight = 6300f;
        private const float OrbitDistance = 6100f;

        private Entity _drone;
        private Entity _rig;
        private Entity _target;   // laser fx entity (spawnfx misc/laser_glow)
        private int _laserFxId;
        private int _explodeFxId;
        private bool _zoomed;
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
            GSCFunctions.PreCacheModel(MissileModel);
            _laserFxId = GSCFunctions.LoadFX("misc/laser_glow");
            _explodeFxId = GSCFunctions.LoadFX("explosions/bouncing_betty_explosion");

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

            // spawnremote + rotateuavrig: the drone is linked to the (stock
            // script-spawned) uav rig, which rotates -360° per 60 s — the linked
            // view slowly drifts around the map. Reuse the stock rig when it
            // exists (targetname "uavrig_script_model"), else spawn our own
            // invisible one above the rider's ground spot.
            Entity rig = GSCFunctions.GetEnt("uavrig_script_model", "targetname");
            Vector3 rigPos = rig == null ? player.Origin : rig.Origin;
            Vector3 offset = new Vector3(OrbitDistance, 0, OrbitHeight);
            offset.Normalize();
            offset *= OrbitDistance;

            if (rig == null)
            {
                rig = GSCFunctions.Spawn("script_model", rigPos);
                rig.Angles = new Vector3(0, 115, 0); // stock rig orientation
                _rig = rig;
            }

            _drone = GSCFunctions.Spawn("script_model", rigPos);
            GSCFunctions.LinkTo(_drone, rig, "tag_origin", offset, new Vector3(0, -90, 10));
            GSCFunctions.SetModel(_drone, "vehicle_predator_b");
            _target = GSCFunctions.SpawnFX(_laserFxId, rigPos + offset); // remotetargeting laser entity

            if (_rig != null)
            {
                rig.RotateYaw(-360f, 60f);
                OnInterval(60000, () =>
                {
                    rig.RotateYaw(-360f, 60f);
                    return _riding;
                });
            }
            _ammo = MaxAmmo;
            _ticks = 0;
            _fires = 0;
            _lastFireTick = -FireCooldownTicks;
            _riding = true;
            Log("START rider=" + player.EntRef + " (" + player.Name + ") rig=" + (rig != null) + " drone@" + (rigPos + offset));

            // no transition overlay — the stock remote mortar has none; the
            // mortar_remote weapon view takes over instantly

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
                    GSCFunctions.TriggerFX(_target);
                }

                // remotezoom (ads-hold variant): swap ride/zoom weapons on ADS
                bool ads = _rider.AdsButtonPressed();
                if (ads && !_zoomed)
                {
                    _rider.GiveWeapon(ZoomWeapon);
                    _rider.SwitchToWeapon(ZoomWeapon);
                    _zoomed = true;
                }
                else if (!ads && _zoomed)
                {
                    _rider.GiveWeapon(RideWeapon);
                    _rider.SwitchToWeapon(RideWeapon);
                    _zoomed = false;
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

            // recreated missile_settargetent/flightmodedirect: a manually flown
            // projectile that homes to the LIVE laser point every tick.
            Vector3 from = _drone.Origin - new Vector3(0, 0, 25);
            Entity missile = GSCFunctions.Spawn("script_model", from);
            GSCFunctions.SetModel(missile, MissileModel);
            Entity rider = _rider;
            OnInterval(50, () => HomingTick(missile, rider));

            GSCFunctions.Earthquake(0.3f, 0.5f, _drone.Origin, 256);
            _rider.PlayLocalSound("reaper_fire");
            _rider.SetClientDvar("ui_reaper_ammoCount", _ammo);
            _fires++;
            Log("FIRE " + _fires + "/" + MaxAmmo + " from=" + from + " missile=" +
                (missile == null ? "<null>" : missile.EntRef.ToString()));
        }

        private bool HomingTick(Entity missile, Entity rider)
        {
            if (!_riding)
            {
                return false;
            }

            try
            {
                Vector3 to = _target.Origin;   // the LIVE laser point — true guidance
                Vector3 pos = missile.Origin;
                Vector3 dir = to - pos;
                float dist = dir.Length();
                const float step = 300f;       // 6000 u/s at 50 ms

                if (dist <= step)
                {
                    GSCFunctions.PlayFX(_explodeFxId, to);
                    GSCFunctions.RadiusDamage(to, 384, 600, 300, rider, "MOD_EXPLOSIVE", MissileWeapon);
                    GSCFunctions.Delete(missile);
                    return false;
                }

                dir.Normalize();
                missile.Origin = pos + (dir * step);
                return true;
            }
            catch
            {
                return false; // missile entity is gone
            }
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

            if (_rig != null)
            {
                GSCFunctions.Delete(_rig);
                _rig = null;
            }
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
