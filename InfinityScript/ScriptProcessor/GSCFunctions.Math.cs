﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Math helpers, including pure .NET ones.
    public static partial class GSCFunctions
    {
        public static float ACos(float cosValue)
        {
            Function.Call(ScriptNames.FunctionList.acos, cosValue);
            return Function.GetReturnsAsFloat();
        }

        public static float ASin(float sinValue)
        {
            Function.Call(ScriptNames.FunctionList.asin, sinValue);
            return Function.GetReturnsAsFloat();
        }

        public static float ATan(float tanValue)
        {
            Function.Call(ScriptNames.FunctionList.atan, tanValue);
            return Function.GetReturnsAsFloat();
        }

        public static float Cos(float angle)
        {
            Function.Call(ScriptNames.FunctionList.cos, angle);
            return Function.GetReturnsAsFloat();
        }

        public static int Int(float value)
        {
            return (int)value;
        }

        public static float Float(string value)
        {
            return float.Parse(value);
        }

        public static Vector3 PointOnSegmentNearestToPoint(Vector3 segmentA, Vector3 segmentB, Vector3 point)
        {
            Function.Call(ScriptNames.FunctionList.pointonsegmentnearesttopoint, segmentA, segmentB, point);
            return Function.GetReturnsAsVector3();
        }

        public static float RandomFloat(float max)
        {
            Function.Call(ScriptNames.FunctionList.randomfloat, max);
            return Function.GetReturnsAsFloat();
        }

        public static float RandomFloatRange(float min, float max)
        {
            Function.Call(ScriptNames.FunctionList.randomfloatrange, min, max);
            return Function.GetReturnsAsFloat();
        }

        public static int RandomInt(int max)
        {
            Function.Call(ScriptNames.FunctionList.randomint, max);
            return Function.GetReturnsAsInt();
        }

        public static int RandomIntRange(int min, int max)
        {
            Function.Call(ScriptNames.FunctionList.randomintrange, min, max);
            return Function.GetReturnsAsInt();
        }

        public static float Sin(float angle)
        {
            Function.Call(ScriptNames.FunctionList.sin, angle);
            return Function.GetReturnsAsFloat();
        }

        public static float Tan(float angle)
        {
            Function.Call(ScriptNames.FunctionList.tan, angle);
            return Function.GetReturnsAsFloat();
        }

        public static Vector3 VectorFromLineToPoint(Vector3 segmentA, Vector3 segmentB, Vector3 point)
        {
            Function.Call(ScriptNames.FunctionList.vectorfromlinetopoint, segmentA, segmentB, point);
            return Function.GetReturnsAsVector3();
        }

        public static float Abs(float input)
        {
            Function.Call(ScriptNames.FunctionList.abs, input);
            return Function.GetReturnsAsFloat();
        }

        public static float Min(float input, float minimum)
        {
            Function.Call(ScriptNames.FunctionList.min, input, minimum);
            return Function.GetReturnsAsFloat();
        }

        public static float Max(float input, float maximum)
        {
            Function.Call(ScriptNames.FunctionList.max, input, maximum);
            return Function.GetReturnsAsFloat();
        }

        public static float Floor(float input)
        {
            Function.Call(ScriptNames.FunctionList.floor, input);
            return Function.GetReturnsAsFloat();
        }

        public static float Ceil(float input)
        {
            Function.Call(ScriptNames.FunctionList.ceil, input);
            return Function.GetReturnsAsFloat();
        }

        public static float Exp(float input)
        {
            Function.Call(ScriptNames.FunctionList.exp, input);
            return Function.GetReturnsAsFloat();
        }

        public static float Log(float input)
        {
            Function.Call(ScriptNames.FunctionList.log, input);
            return Function.GetReturnsAsFloat();
        }

        public static float Sqrt(float input)
        {
            return (float)Math.Sqrt(input);
        }

        public static float Squared(float input)
        {
            return input *= input;
        }

        public static float Clamp(float input, float minimum, float maximum)
        {
            Function.Call(ScriptNames.FunctionList.clamp, input, minimum, maximum);
            return Function.GetReturnsAsFloat();
        }

        public static Vector3 AngleClamp(Vector3 angle, float minimum, float maximum)
        {
            Function.Call(ScriptNames.FunctionList.angleclamp, angle, minimum, maximum);
            return Function.GetReturnsAsVector3();
        }
    }
}
