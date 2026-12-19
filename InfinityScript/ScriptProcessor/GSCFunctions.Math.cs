﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static float ACos(float cosValue)
        {
            Function.Call(ScriptNames.FunctionList.acos, cosValue);
            return (float)Function.GetReturns();
        }

        public static float ASin(float sinValue)
        {
            Function.Call(ScriptNames.FunctionList.asin, sinValue);
            return (float)Function.GetReturns();
        }

        public static float ATan(float tanValue)
        {
            Function.Call(ScriptNames.FunctionList.atan, tanValue);
            return (float)Function.GetReturns();
        }

        public static float Cos(float angle)
        {
            Function.Call(ScriptNames.FunctionList.cos, angle);
            return (float)Function.GetReturns();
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
            return (Vector3)Function.GetReturns();
        }

        public static float RandomFloat(float max)
        {
            Function.Call(ScriptNames.FunctionList.randomfloat, max);
            return (float)Function.GetReturns();
        }

        public static float RandomFloatRange(float min, float max)
        {
            Function.Call(ScriptNames.FunctionList.randomfloatrange, min, max);
            return (float)Function.GetReturns();
        }

        public static int RandomInt(int max)
        {
            Function.Call(ScriptNames.FunctionList.randomint, max);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static int RandomIntRange(int min, int max)
        {
            Function.Call(ScriptNames.FunctionList.randomintrange, min, max);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static float Sin(float angle)
        {
            Function.Call(ScriptNames.FunctionList.sin, angle);
            return (float)Function.GetReturns();
        }

        public static float Tan(float angle)
        {
            Function.Call(ScriptNames.FunctionList.tan, angle);
            return (float)Function.GetReturns();
        }

        public static Vector3 VectorFromLineToPoint(Vector3 segmentA, Vector3 segmentB, Vector3 point)
        {
            Function.Call(ScriptNames.FunctionList.vectorfromlinetopoint, segmentA, segmentB, point);
            return (Vector3)Function.GetReturns();
        }

        public static float Abs(float input)
        {
            Function.Call(ScriptNames.FunctionList.abs, input);
            return (float)Function.GetReturns();
        }

        public static float Min(float input, float minimum)
        {
            Function.Call(ScriptNames.FunctionList.min, input, minimum);
            return (float)Function.GetReturns();
        }

        public static float Max(float input, float maximum)
        {
            Function.Call(ScriptNames.FunctionList.max, input, maximum);
            return (float)Function.GetReturns();
        }

        public static float Floor(float input)
        {
            Function.Call(ScriptNames.FunctionList.floor, input);
            return (float)Function.GetReturns();
        }

        public static float Ceil(float input)
        {
            Function.Call(ScriptNames.FunctionList.ceil, input);
            return (float)Function.GetReturns();
        }

        public static float Exp(float input)
        {
            Function.Call(ScriptNames.FunctionList.exp, input);
            return (float)Function.GetReturns();
        }

        public static float Log(float input)
        {
            Function.Call(ScriptNames.FunctionList.log, input);
            return (float)Function.GetReturns();
        }

        public static float Sqrt(float input)
        {
            return (float)Math.Sqrt((double)input);
        }

        public static float Squared(float input)
        {
            return input *= input;
        }

        public static float Clamp(float input, float minimum, float maximum)
        {
            Function.Call(ScriptNames.FunctionList.clamp, input, minimum, maximum);
            return (float)Function.GetReturns();
        }

        public static Vector3 AngleClamp(Vector3 angle, float minimum, float maximum)
        {
            Function.Call(ScriptNames.FunctionList.angleclamp, angle, minimum, maximum);
            return (Vector3)Function.GetReturns();
        }
    }
}
