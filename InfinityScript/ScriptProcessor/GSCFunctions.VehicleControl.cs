﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static void ClearTurretTarget(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.clearturrettarget);
        }

        public static void FireWeapon(this Entity vehicle, string barrelTag = "", Entity targetEnt = null, Vector3? targetOffset = null)
        {
            Function.SetEntRef(vehicle.EntRef);
            if (string.IsNullOrEmpty(barrelTag) && targetEnt == null && !targetOffset.HasValue)
            {
                Function.Call(ScriptNames.FunctionList.fireweapon);
            }
            else if (!string.IsNullOrEmpty(barrelTag) && targetEnt == null)
            {
                Function.Call(ScriptNames.FunctionList.fireweapon, barrelTag);
            }
            else if (!string.IsNullOrEmpty(barrelTag) && targetEnt != null && !targetOffset.HasValue)
            {
                Function.Call(ScriptNames.FunctionList.fireweapon, barrelTag, targetEnt);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.fireweapon, barrelTag, targetEnt, targetOffset.HasValue ? (Parameter)targetOffset.GetValueOrDefault() : null);
            }
        }

        public static void FreeVehicle(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.freevehicle);
        }

        public static Entity GetAttachPos(this Entity vehicle, Entity node)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.getattachpos, node);
            return (Entity)Function.GetReturns();
        }

        public static float GetGoalSpeedMPH(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.getgoalspeedmph);
            return (float)Function.GetReturns();
        }

        public static int GetSpeed(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.getspeed);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static Entity GetVehicleOwner(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.getvehicleowner);
            return (Entity)Function.GetReturns();
        }

        public static string GetWheelSurface(this Entity vehicle, string wheel)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.getwheelsurface, wheel);
            return (string)Function.GetReturns();
        }

        public static bool IsTurretReady(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.isturretready);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void JoltBody(this Entity vehicle, Vector3 joltPosition, float intensity, float fraction = 0.0f, float deceleration = 0.0f)
        {
            if (fraction > 1.0)
            {
                fraction = 1f;
            }

            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.joltbody, joltPosition, intensity, fraction, deceleration);
        }

        public static void ResumeSpeed(this Entity vehicle, float acceleration)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.resumespeed, acceleration);
        }

        public static void SetAcceleration(this Entity vehicle, float acceleration)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setacceleration, acceleration);
        }

        public static void SetAirResistance(this Entity vehicle, float maxResistanceSpeed)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setairresistance, maxResistanceSpeed);
        }

        public static void SetDeceleration(this Entity vehicle, float deceleration)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setdeceleration, deceleration);
        }

        public static void SetGoalYaw(this Entity vehicle, float yaw)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setgoalyaw, yaw);
        }

        public static void SetHoverParams(this Entity vehicle, int radius, float speed, float accel)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.sethoverparams, radius, speed, accel);
        }

        public static void SetJitterParams(this Entity vehicle, Vector3 range, float minPeriod, float maxPeriod)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setjitterparams, range, minPeriod, maxPeriod);
        }

        public static void SetLookAtEnt(this Entity vehicle, Entity entity)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setlookatent, entity);
        }

        public static void SetMaxPitchRoll(this Entity vehicle, float pitch, float roll)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setmaxpitchroll, pitch, roll);
        }

        public static void SetNearGoalNotifyDist(this Entity vehicle, float dist)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setneargoalnotifydist, dist);
        }

        public static void SetSpeed(this Entity vehicle, int speed)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setspeed, speed);
        }

        public static void SetSpeed(this Entity vehicle, int speed, int acceleration)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setspeed, speed, acceleration);
        }

        public static void SetSpeed(this Entity vehicle, int speed, int acceleration, int deceleration)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setspeed, speed, acceleration, deceleration);
        }

        public static void SetSpeedImmediate(this Entity vehicle, int speed)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setspeedimmediate, speed);
        }

        public static void SetSpeedImmediate(this Entity vehicle, int speed, int acceleration)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setspeedimmediate, speed, acceleration);
        }

        public static void SetSpeedImmediate(this Entity vehicle, int speed, int acceleration, int deceleration)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setspeedimmediate, speed, acceleration, deceleration);
        }

        public static void SetSwitchNode(this Entity vehicle, Entity sourceNode, Entity destNode)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setswitchnode, sourceNode, destNode);
        }

        public static void SetTargetYaw(this Entity vehicle, float yaw)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.settargetyaw, yaw);
        }

        public static void SetTurningAbility(this Entity vehicle, float ability)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setturningability, ability);
        }

        public static void SetTurretTargetEnt(this Entity vehicle, Entity target, Vector3? offset = null)
        {
            Function.SetEntRef(vehicle.EntRef);
            if (offset.HasValue)
            {
                Function.Call(ScriptNames.FunctionList.setturrettargetent, target, offset.HasValue ? (Parameter)offset.GetValueOrDefault() : null);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.setturrettargetent, target);
            }
        }

        public static void SetTurretTargetVec(this Entity vehicle, Vector3 target)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setturrettargetvec, target);
        }

        public static void SetVehGoalPos(this Entity vehicle, Vector3 goal, bool stopAtGoal)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setvehgoalpos, goal, stopAtGoal);
        }

        public static void SetVehicleLookAtText(this Entity vehicle, string text1, string text2 = "")
        {
            Function.SetEntRef(vehicle.EntRef);
            if (!string.IsNullOrEmpty(text2))
            {
                Function.Call(ScriptNames.FunctionList.setvehiclelookattext, text1, text2);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.setvehiclelookattext, text1);
            }
        }

        public static void SetVehicleTeam(this Entity vehicle, string team)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setvehicleteam, team);
        }

        public static void SetVehWeapon(this Entity vehicle, string weapon)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setvehweapon, weapon);
        }

        public static void SetWaitSpeed(this Entity vehicle, int speed)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setwaitspeed, speed);
        }

        public static void SetYawSpeed(this Entity vehicle, int speed, int acceleration)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setyawspeed, speed, acceleration);
        }

        public static void SetYawSpeed(this Entity vehicle, int speed, int acceleration, int deceleration)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setyawspeed, speed, acceleration, deceleration);
        }

        public static void SetYawSpeed(this Entity vehicle, int speed, int acceleration, int deceleration, float overshootPercent)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setyawspeed, speed, acceleration, deceleration, overshootPercent);
        }

        public static void SetYawSpeedByName(this Entity vehicle, string name)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.setyawspeedbyname, name);
        }

        public static void StartPath(this Entity vehicle, int nodeIndex)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.startpath, nodeIndex);
        }

        public static void HeliSetAI(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.helisetai);
        }

        public static bool CanTurretGetTargetPoint(this Entity vehicle, Vector3 target)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.canturretgettargetpoint, target);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void VehicleTurretControlOn(this Entity vehicle, Entity player)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.vehicleturretcontrolon, player);
        }

        public static void VehicleTurretControlOff(this Entity vehicle, Entity player)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.vehicleturretcontroloff, player);
        }

        public static void Vehicle_Teleport(this Entity vehicle, Vector3 pos)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.vehicle_teleport, pos);
        }

        public static Vector3 GetAttachPos(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.getattachpos);
            return (Vector3)Function.GetReturns();
        }

        public static void Vehicle_FinishDamage(this Entity vehicle, Entity inflictor, Entity attacker, int damage, int damageFlags, string meansOfDeath, string weapon, Vector3 point, Vector3 dir, string hitLoc, int timeOffset, int modelIndex, string partName)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.vehicle_finishdamage, inflictor, attacker, damage, damageFlags, meansOfDeath, weapon, point, dir, hitLoc, timeOffset, modelIndex, partName);
        }

        public static void RotateYaw(this Entity vehicle, int yaw, int time, int acceleration, int deceleration)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.rotateyaw, yaw, time, acceleration, deceleration);
        }

        public static Vector3 Vehicle_GetVelocity(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.vehicle_getvelocity);
            return (Vector3)Function.GetReturns();
        }

        public static Vector3 GetBodyVelocity(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.getbodyvelocity);
            return (Vector3)Function.GetReturns();
        }

        public static float GetSteering(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.getsteering);
            return (float)Function.GetReturns();
        }

        public static float GetThrottle(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.getthrottle);
            return (float)Function.GetReturns();
        }

        public static void TurnEngineOff(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.turnengineoff);
        }

        public static void TurnEngineOn(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.turnengineon);
        }

        public static void DriveTo(this Entity vehicle, Vector3 position, float speed)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.vehicledriveto, position, speed);
        }

        public static void DoSpawn(this Entity vehicle, string targetName)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.dospawn, targetName);
        }

        public static bool IsPhysVeh(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.isphysveh);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void Phys_Crash(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.phys_crash);
        }

        public static void Phys_Launch(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.phys_launch);
        }

        public static void Phys_DisableCrashing(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.phys_disablecrashing);
        }

        public static void Phys_EnableCrashing(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.phys_enablecrashing);
        }

        public static void Phys_SetSpeed(this Entity vehicle, float speed)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.phys_setspeed, speed);
        }

        public static void Phys_SetConveyerBelt(this Entity vehicle, float speed)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.phys_setconveyerbelt, speed);
        }

        public static void FreeHelicopter(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.freehelicopter);
        }
    }
}
