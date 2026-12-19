﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Entity movement, rotation, physics and objective markers.
    public static partial class GSCFunctions
    {
        public static void MoveGravity(this Entity entity, Vector3 velocity, int time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.movegravity, velocity, time);
        }

        public static void MoveTo(this Entity entity, Vector3 point, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.moveto, point, time);
        }

        public static void MoveTo(this Entity entity, Vector3 point, float time, float accelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.moveto, point, time, accelTime);
        }

        public static void MoveTo(this Entity entity, Vector3 point, float time, float accelTime, float decelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.moveto, point, time, accelTime, decelTime);
        }

        public static void MoveX(this Entity entity, float point, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.movex, point, time);
        }

        public static void MoveX(this Entity entity, float point, float time, float accelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.movex, point, time, accelTime);
        }

        public static void MoveX(this Entity entity, float point, float time, float accelTime, float decelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.movex, point, time, accelTime, decelTime);
        }

        public static void MoveY(this Entity entity, float point, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.movey, point, time);
        }

        public static void MoveY(this Entity entity, float point, float time, float accelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.movey, point, time, accelTime);
        }

        public static void MoveY(this Entity entity, float point, float time, float accelTime, float decelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.movey, point, time, accelTime, decelTime);
        }

        public static void MoveZ(this Entity entity, float point, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.movez, point, time);
        }

        public static void MoveZ(this Entity entity, float point, float time, float accelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.movez, point, time, accelTime);
        }

        public static void MoveZ(this Entity entity, float point, float time, float accelTime, float decelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.movez, point, time, accelTime, decelTime);
        }

        public static void NotSolid(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.notsolid);
        }

        public static void PhysicsLaunchClient(this Entity entity, Vector3 point, Vector3 force)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.physicslaunchclient, point, force);
        }

        public static void PhysicsLaunchServer(this Entity entity, Vector3 point, Vector3 force)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.physicslaunchserver, point, force);
        }

        public static void RotatePitch(this Entity entity, int pitch, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotatepitch, pitch, time);
        }

        public static void RotatePitch(this Entity entity, int pitch, float time, float accelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotatepitch, pitch, time, accelTime);
        }

        public static void RotatePitch(this Entity entity, int pitch, float time, float accelTime, float decelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotatepitch, pitch, time, accelTime, decelTime);
        }

        public static void RotateRoll(this Entity entity, int roll, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotateroll, roll, time);
        }

        public static void RotateRoll(this Entity entity, int roll, float time, float accelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotateroll, roll, time, accelTime);
        }

        public static void RotateRoll(this Entity entity, int roll, float time, float accelTime, float decelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotateroll, roll, time, accelTime, decelTime);
        }

        public static void RotateTo(this Entity entity, Vector3 angles, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotateto, angles, time);
        }

        public static void RotateTo(this Entity entity, Vector3 angles, float time, float accelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotateto, angles, time, accelTime);
        }

        public static void RotateTo(this Entity entity, Vector3 angles, float time, float accelTime, float decelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotateto, angles, time, accelTime, decelTime);
        }

        public static void RotateVelocity(this Entity entity, Vector3 velocity, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotatevelocity, velocity, time);
        }

        public static void RotateVelocity(this Entity entity, Vector3 velocity, float time, float accelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotatevelocity, velocity, time, accelTime);
        }

        public static void RotateVelocity(this Entity entity, Vector3 velocity, float time, float accelTime, float decelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotatevelocity, velocity, time, accelTime, decelTime);
        }

        public static void RotateYaw(this Entity entity, int yaw, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotateyaw, yaw, time);
        }

        public static void RotateYaw(this Entity entity, int yaw, float time, float accelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotateyaw, yaw, time, accelTime);
        }

        public static void RotateYaw(this Entity entity, int yaw, float time, float accelTime, float decelTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.rotateyaw, yaw, time, accelTime, decelTime);
        }

        public static void Solid(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.solid);
        }

        public static void Vibrate(this Entity entity, Vector3 direction, float amplitude, float period, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.vibrate, direction, amplitude, period, time);
        }

        public static void MoveSlide(this Entity entity, Vector3 point, float time, Vector3 velocity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.moveslide, point, time, velocity);
        }

        public static void StopMoveSlide(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.stopmoveslide);
        }

        public static void AddPitch(this Entity entity, int pitch)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.addpitch, pitch);
        }

        public static void AddYaw(this Entity entity, int yaw)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.addyaw, yaw);
        }

        public static void AddRoll(this Entity entity, int roll)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.addroll, roll);
        }

        public static void PhysicsLaunchServerItem(this Entity entity, Vector3 point, Vector3 force)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.physicslaunchserveritem, point, force);
        }

        public static void TransformMove(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.transformmove, entity);
        }

        public static void PhysicsExplosionSphere(Vector3 center, int radius, int height, int force)
        {
            Function.Call(ScriptNames.FunctionList.physicsexplosionsphere, center, radius, height, force);
        }

        public static void PhysicsExplosionCylinder(Vector3 center, int radius, int height, int force)
        {
            Function.Call(ScriptNames.FunctionList.physicsexplosioncylinder, center, radius, height, force);
        }

        public static void PhysicsJolt(Vector3 center, int outerRadius, int innerRadius, int force)
        {
            Function.Call(ScriptNames.FunctionList.physicsjolt, center, outerRadius, innerRadius, force);
        }

        public static void PhysicsJitter(Vector3 center, int outerRadius, int innerRadius, float minDisplacement, float maxDisplacement)
        {
            Function.Call(ScriptNames.FunctionList.physicsjitter, center, outerRadius, innerRadius, minDisplacement, maxDisplacement);
        }
    }
}
