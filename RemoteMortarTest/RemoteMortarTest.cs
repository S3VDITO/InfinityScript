namespace RemoteMortarTest
{
    using System;
    using System.Collections.Generic;
    using System.IO;
    using InfinityScript;

    /// <summary>
    /// Playable C# port of the stock MW3 killstreak GSC
    /// maps/mp/killstreaks/_remotemortar.gsc (decompiled from the Pluto IW5
    /// dump). Say <c>!mortar</c> to ride the reaper drone (view linked to the
    /// drone orbiting the map on its rig, thermal on), aim with the mouse —
    /// the laser fx point follows the bullettraced aim position — and +attack
    /// fires guided mortar rounds: MagicBullet + SetFlightModeDirect, then
    /// SetTargetPos retargets every flying missile to the LIVE laser point
    /// each tick (recreates missile_settargetent homing without the missing
    /// builtin ids). ADS press toggles the zoom weapon. Say <c>!end</c> to
    /// leave. Log: scripts\remotemortar_test.log.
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
        private Entity _rig;
        private Entity _target;   // laser fx entity (spawnfx misc/laser_glow)
        private Entity _rider;
        private string _restoreWeapon;
        private int _laserFxId;
        private int _ammo;
        private int _ticks;
        private int _lastFireTick;
        private int _fires;
        private bool _riding;
        private bool _zoomed;
        private bool _adsPrev;
        private bool _thermal = true;
        private bool _usePrev;
        private readonly List<Entity> _missiles = new List<Entity>();

        private static bool _triggerArmed = true;

        public RemoteMortarTest()
        {
            // precache/loadfx run in StartRide (the map must be loaded first —
            // this ctor runs at assembly load, way before the fx system is ready).

            // Auto-test: the first connecting bot (EntRef < 10) takes a ride so
            // the whole path runs unattended; humans join with !mortar.
            PlayerConnected += player =>
            {
                if (_triggerArmed && player.EntRef >= 0 && player.EntRef < 10)
                {
                    _triggerArmed = false;
                    Log("auto-test bot: entRef=" + player.EntRef + " name=" + player.Name);
                    AfterDelay(15000, () =>
                    {
                        try
                        {
                            StartRide(player);
                        }
                        catch (Exception ex)
                        {
                            Log("AUTO-START FAILED: " + ex);
                        }
                    });
                }
            };

            // Leave the ride when the rider dies or disconnects.
            Notifiable.Notified += (entRef, notify, parameters) =>
            {
                if (_riding && _rider != null && entRef == _rider.EntRef && (notify == "death" || notify == "disconnect"))
                {
                    Log("rider " + notify + " — ending ride");
                    EndRide();
                }
            };

            Log("=== loaded v4 (say !mortar / !end) ===");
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
            // at ride time the map is loaded — precache sticks (stock init())
            GSCFunctions.PreCacheItem(MissileWeapon);
            GSCFunctions.PreCacheItem(RideWeapon);
            GSCFunctions.PreCacheItem(ZoomWeapon);
            _laserFxId = GSCFunctions.LoadFX("misc/laser_glow");
            Log("precache: laserFx=" + _laserFxId);

            _rider = player;
            _restoreWeapon = player.GetCurrentWeapon();

            // spawnremote + rotateuavrig: the drone is linked to the uav rig,
            // which rotates -360° per 60 s — the linked view slowly drifts
            // around the map. Reuse the stock rig when it exists (targetname
            // "uavrig_script_model"), else spawn our own invisible one above
            // the rider's ground spot.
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
            _ammo = MaxAmmo;
            _ticks = 0;
            _fires = 0;
            _lastFireTick = -FireCooldownTicks;
            _missiles.Clear();
            _zoomed = false;
            _adsPrev = false;
            _riding = true;
            Log("START rider=" + player.EntRef + " (" + player.Name + ") rig=" + (rig != null) + " drone@" + (rigPos + offset) +
                " eye@" + player.GetEye() + " angles@" + player.Angles);

            player.GiveWeapon(RideWeapon);
            player.SwitchToWeapon(RideWeapon);
            player.PlayerLinkWeaponViewToDelta(_drone, "tag_player", 1.0f, 40, 40, 25, 40);

            // lookcenter: after the link settles, aim the view down at the rig
            AfterDelay(250, () =>
            {
                try
                {
                    Vector3 look = GSCFunctions.VectorToAngles(rigPos - _rider.GetEye());
                    _rider.SetPlayerAngles(look);
                    Log("lookcenter: set " + look + " now=" + _rider.Angles + " eye=" + _rider.GetEye());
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
            _thermal = true;
            _usePrev = false;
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
                // Ignore the drone — the eye sits inside its hull, without the
                // ignore the ray hits the drone's own model (the laser would
                // stick to the hull ~1500 units from the origin).
                Vector3 eye = _rider.GetEye();
                Vector3 forward = GSCFunctions.AnglesToForward(_rider.GetPlayerAngles());
                ScriptArray trace = GSCFunctions.BulletTrace(eye, eye + (forward * 15000), false, _drone);
                Parameter position = trace["position"];
                if (position != null && position.Type == VariableType.Vector)
                {
                    _target.Origin = position.As<Vector3>();
                }

                // recreated missile_settargetent homing: retarget every flying
                // missile to the LIVE laser point (flightmode direct). Origin
                // read doubles as a liveness check (freed entities throw).
                if (_missiles.Count > 0)
                {
                    Vector3 laser = _target.Origin;
                    var alive = new List<Entity>();
                    foreach (Entity missile in _missiles)
                    {
                        try
                        {
                            Vector3 mpos = missile.Origin;
                            if ((mpos - laser).Length() < 300f)
                            {
                                Log("missile impact-ish @" + mpos);
                            }

                            missile.SetTargetPos(laser);
                            alive.Add(missile);
                        }
                        catch
                        {
                            Log("missile gone (exploded/retarget dropped)");
                        }
                    }

                    _missiles.Clear();
                    _missiles.AddRange(alive);
                }

                // remotezoom: each ADS press toggles the zoom weapon. Switching
                // weapons cancels ADS, so this must be edge-triggered — hold
                // would flip-flop between the two weapons every tick.
                bool ads = _rider.AdsButtonPressed();
                if (ads && !_adsPrev)
                {
                    _zoomed = !_zoomed;
                    if (_zoomed)
                    {
                        _rider.GiveWeapon(ZoomWeapon);
                        _rider.SwitchToWeapon(ZoomWeapon);
                    }
                    else
                    {
                        _rider.GiveWeapon(RideWeapon);
                        _rider.SwitchToWeapon(RideWeapon);
                    }
                }

                _adsPrev = ads;

                // thermal toggle on USE button (edge-triggered like the zoom)
                bool use = _rider.UseButtonPressed();
                if (use && !_usePrev)
                {
                    _thermal = !_thermal;
                    if (_thermal)
                    {
                        _rider.ThermalVisionOn();
                        _rider.ThermalVisionFOFOverlayOn();
                    }
                    else
                    {
                        _rider.ThermalVisionOff();
                        _rider.ThermalVisionFOFOverlayOff();
                    }

                    Log("thermal " + (_thermal ? "on" : "off"));
                }

                _usePrev = use;

                if (_ticks % 40 == 0)
                {
                    string targetRead;
                    try
                    {
                        targetRead = _target.Origin.ToString();
                    }
                    catch
                    {
                        targetRead = "<gone>";
                    }

                    Log("tick " + _ticks + " angles=" + _rider.GetPlayerAngles() + " eye=" + _rider.GetEye() +
                        " keys=[" + string.Join(",", trace.Keys) + "] pos=" +
                        (position == null ? "<null>" : position.ToString()) + " targetRead=" + targetRead +
                        " missiles=" + _missiles.Count);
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

            // remotefiring: launch from the rider's eye offset left-down of the
            // camera (the view link moves the eye to the drone), toward the
            // laser point — then engine-guided via SetTargetPos retargeting.
            Vector3 eye = _rider.GetEye();
            Vector3 angles = _rider.GetPlayerAngles();
            Vector3 from = eye + (GSCFunctions.AnglesToForward(angles) * 100) + (GSCFunctions.AnglesToRight(angles) * -100);
            Vector3 to = _target.Origin;
            Entity missile = GSCFunctions.MagicBullet(MissileWeapon, from, to, _rider);

            if (missile != null)
            {
                missile.SetFlightModeDirect();
                missile.SetTargetPos(to);
                _missiles.Add(missile);
            }

            GSCFunctions.Earthquake(0.3f, 0.5f, _drone.Origin, 256);
            _rider.PlayLocalSound("reaper_fire");
            _rider.SetClientDvar("ui_reaper_ammoCount", _ammo);
            _fires++;
            Log("FIRE " + _fires + "/" + MaxAmmo + " from=" + from + " to=" + to +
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
