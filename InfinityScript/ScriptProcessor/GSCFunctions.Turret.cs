﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static Entity GetTurretTarget(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getturrettarget);
            return (Entity)Function.GetReturns();
        }

        public static bool IsFiringTurret(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.isfiringturret);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void RestoreDefaultDropPitch(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.restoredefaultdroppitch);
        }

        public static void SetAISpread(this Entity entity, float spread)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setaispread, spread);
        }

        public static void SetBottomArc(this Entity entity, int angle)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setbottomarc, angle);
        }

        public static void SetConvergenceTime(this Entity entity, float time, string type = "yaw")
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setconvergencetime, time, type);
        }

        public static void SetDefaultDropPitch(this Entity entity, float pitch)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setdefaultdroppitch, pitch);
        }

        public static void SetLeftArc(this Entity entity, int angle)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setleftarc, angle);
        }

        public static void SetMode(this Entity entity, string mode)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setmode, mode);
        }

        public static void SetPlayerSpread(this Entity entity, float spread)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setplayerspread, spread);
        }

        public static void SetRightArc(this Entity entity, int angle)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setrightarc, angle);
        }

        public static void SetSupressionTime(this Entity entity, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setsuppressiontime, time);
        }

        public static void SetTargetEntity(this Entity entity, Entity target)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.settargetentity, target);
        }

        public static void SetTopArc(this Entity entity, int angle)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.settoparc, angle);
        }

        public static void SetTurretTeam(this Entity entity, string team)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setturretteam, team);
        }

        public static void ShootTurret(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.shootturret);
        }

        public static void StartFiring(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.startfiring);
        }

        public static void StopFiring(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.stopfiring);
        }

        public static void TurretFireDisable(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.turretfiredisable);
        }

        public static void TurretFireEnable(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.turretfireenable);
        }

        public static void StartBarrelSpin(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.startbarrelspin);
        }

        public static void StopBarrelSpin(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.stopbarrelspin);
        }

        public static float GetBarrelSpinRate(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getbarrelspinrate);
            return (float)Function.GetReturns();
        }

        public static void RemoteControlTurret(this Entity entity, Entity turret)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.remotecontrolturret, turret);
        }

        public static void RemoteControlTurretOff(this Entity entity, Entity turret)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.remotecontrolturretoff, turret);
        }

        public static Entity GetTurretOwner(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getturretowner);
            return (Entity)Function.GetReturns();
        }

        public static void SetSentryOwner(this Entity entity, Entity owner)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setsentryowner, owner);
        }

        public static void SetSentryCarrier(this Entity entity, Entity carrier)
        {
            Function.SetEntRef(entity.EntRef);
            if (carrier != null)
            {
                Function.Call(ScriptNames.FunctionList.setsentrycarrier, carrier);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.setsentrycarrier);
            }
        }

        public static void SetTurretMinimapVisible(this Entity entity, bool visible)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setturretminimapvisible, visible);
        }

        public static void SnapToTargetEntity(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.snaptotargetentity);
        }

        public static void SetConvergenceHeightPercent(this Entity entity, float percent)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setconvergenceheightpercent, percent);
        }

        public static void MakeTurretSolid(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.maketurretsolid);
        }

        public static void MakeTurretOperable(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.maketurretoperable);
        }

        public static void MakeTurretInOperable(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.maketurretinoperable);
        }

        public static void SetTurretAccuracy(this Entity entity, float accuracy)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setturretaccuracy, accuracy);
        }

        public static void SetAutoRotationDelay(this Entity entity, float delay)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setautorotationdelay, delay);
        }

        public static void SetTurretModeChangeWait(this Entity entity, bool wait)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setturretmodechangewait, wait);
        }

        public static void RemoteControlVehicle(this Entity entity, Entity vehicle)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.remotecontrolvehicle, vehicle);
        }

        public static void RemoteControlVehicleOff(this Entity entity, Entity vehicle)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.remotecontrolvehicleoff, vehicle);
        }

        public static bool IsFiringVehicleTurret(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.isfiringvehicleturret);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }
    }
}
