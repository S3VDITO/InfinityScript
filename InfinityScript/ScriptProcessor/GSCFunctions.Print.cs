﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Level-wide print helpers and print channels.
    public static partial class GSCFunctions
    {
        public static void IPrintLn(string message)
        {
            Function.Call(ScriptNames.FunctionList.iprintln, message);
        }

        public static void IPrintLnBold(string message)
        {
            Function.Call(ScriptNames.FunctionList.iprintlnbold, message);
        }

        public static void Line(Vector3 start, Vector3 end, Vector3? color = null, bool depthTest = false, int duration = 0)
        {
            if (!color.HasValue)
            {
                color = new Vector3?(Vector3.Zero);
            }

            Function.Call(ScriptNames.FunctionList.line, start, end, Optional(color), depthTest, duration);
        }

        public static void Print(string message)
        {
            Function.Call(ScriptNames.FunctionList.print, message);
        }

        public static void Print3d(Vector3 origin, string text, Vector3 color)
        {
            Function.Call(ScriptNames.FunctionList.print3d, origin, text, color);
        }

        public static void Print3d(Vector3 origin, string text, Vector3 color, float alpha)
        {
            Function.Call(ScriptNames.FunctionList.print3d, origin, text, color, alpha);
        }

        public static void Print3d(Vector3 origin, string text, Vector3 color, float alpha, float scale)
        {
            Function.Call(ScriptNames.FunctionList.print3d, origin, text, color, alpha, scale);
        }

        public static void Print3d(Vector3 origin, string text, Vector3 color, float alpha, float scale, int duration)
        {
            Function.Call(ScriptNames.FunctionList.print3d, origin, text, color, alpha, scale, duration);
        }

        public static void PrintLn(string message)
        {
            Function.Call(ScriptNames.FunctionList.println, message);
        }

        public static string SetPrintChannel(string channel)
        {
            Function.Call(ScriptNames.FunctionList.setprintchannel, channel);
            return Function.GetReturnsAsString();
        }
    }
}
