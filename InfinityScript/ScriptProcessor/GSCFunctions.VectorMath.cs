﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Vector and angle math helpers.
    public static partial class GSCFunctions
    {
        public static Vector3 AnglesToForward(Vector3 angles)
        {
            Function.Call(ScriptNames.FunctionList.anglestoforward, angles);
            return Function.GetReturnsAsVector3();
        }

        public static Vector3 AnglesToRight(Vector3 angles)
        {
            Function.Call(ScriptNames.FunctionList.anglestoright, angles);
            return Function.GetReturnsAsVector3();
        }

        public static Vector3 AnglesToUp(Vector3 angles)
        {
            Function.Call(ScriptNames.FunctionList.anglestoup, angles);
            return Function.GetReturnsAsVector3();
        }

        public static bool Closer(Vector3 reference, Vector3 pointA, Vector3 pointB)
        {
            Function.Call(ScriptNames.FunctionList.closer, reference, pointA, pointB);
            return Function.GetReturnsAsBool();
        }

        public static Vector3 CombineAngles(Vector3 anglesA, Vector3 anglesB)
        {
            Function.Call(ScriptNames.FunctionList.combineangles, anglesA, anglesB);
            return Function.GetReturnsAsVector3();
        }

        public static float Distance(Vector3 pointA, Vector3 pointB)
        {
            Function.Call(ScriptNames.FunctionList.distance, pointA, pointB);
            return Function.GetReturnsAsFloat();
        }

        public static float Distance2D(Vector3 pointA, Vector3 pointB)
        {
            Function.Call(ScriptNames.FunctionList.distance2d, pointA, pointB);
            return Function.GetReturnsAsFloat();
        }

        public static float DistanceSquared(Vector3 pointA, Vector3 pointB)
        {
            Function.Call(ScriptNames.FunctionList.distancesquared, pointA, pointB);
            return Function.GetReturnsAsFloat();
        }

        public static float Length(Vector3 vector)
        {
            Function.Call(ScriptNames.FunctionList.length, vector);
            return Function.GetReturnsAsFloat();
        }

        public static float LengthSquared(Vector3 vector)
        {
            Function.Call(ScriptNames.FunctionList.lengthsquared, vector);
            return Function.GetReturnsAsFloat();
        }

        public static Vector3 VectorDot(Vector3 pointA, Vector3 pointB)
        {
            Function.Call(ScriptNames.FunctionList.vectordot, pointA, pointB);
            return Function.GetReturnsAsVector3();
        }

        public static Vector3 VectorLerp(Vector3 from, Vector3 to, float fraction)
        {
            Function.Call(ScriptNames.FunctionList.vectorlerp, from, to, fraction);
            return Function.GetReturnsAsVector3();
        }

        public static Vector3 VectorNormalize(Vector3 vector)
        {
            Function.Call(ScriptNames.FunctionList.vectornormalize, vector);
            return Function.GetReturnsAsVector3();
        }

        public static Vector3 VectorToAngles(Vector3 vector)
        {
            Function.Call(ScriptNames.FunctionList.vectortoangles, vector);
            return Function.GetReturnsAsVector3();
        }

        public static float VectorToYaw(Vector3 vector)
        {
            Function.Call(ScriptNames.FunctionList.vectortoyaw, vector);
            return Function.GetReturnsAsFloat();
        }

        public static Vector3 GetPointInBounds(this Entity entity, Vector3 point)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getpointinbounds, point);
            return Function.GetReturnsAsVector3();
        }

        public static Vector3 GetGroundPosition(Vector3 origin, float radius)
        {
            Function.Call(ScriptNames.FunctionList.getgroundposition, origin, radius);
            return Function.GetReturnsAsVector3();
        }

        public static Vector3 GetGroundPosition(Vector3 origin, float radius, float traceDistance)
        {
            Function.Call(ScriptNames.FunctionList.getgroundposition, origin, radius, traceDistance);
            return Function.GetReturnsAsVector3();
        }

        public static Vector3 GetGroundPosition(Vector3 origin, float radius, float traceDistance, float traceHeight)
        {
            Function.Call(ScriptNames.FunctionList.getgroundposition, origin, radius, traceDistance, traceHeight);
            return Function.GetReturnsAsVector3();
        }

        /// <summary>Arithmetic mean of the vector values in <paramref name="points"/>; zero vector when none decode.</summary>
        public static Vector3 AveragePoint(ScriptArray points)
        {
            float x = 0;
            float y = 0;
            float z = 0;
            int count = 0;
            foreach (Parameter value in points.Values)
            {
                if (value == null || value.IsNull || value.Type != VariableType.Vector)
                {
                    continue;
                }

                Vector3 point = (Vector3)value.InternalValue;
                x += point.X;
                y += point.Y;
                z += point.Z;
                count++;
            }

            return count == 0 ? Vector3.Zero : new Vector3(x / count, y / count, z / count);
        }

        public static void DisableGrenadeTouchDamage(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.disablegrenadetouchdamage);
        }

        public static void EnableGrenadeTouchDamage(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.enablegrenadetouchdamage);
        }
    }
}
