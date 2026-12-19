﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Dvar access plus a few cheat/system queries.
    public static partial class GSCFunctions
    {
        public static void NoClip(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.noclip);
        }

        public static void Ufo(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.ufo);
        }

        public static float GetBuildVersion()
        {
            Function.Call(ScriptNames.FunctionList.getbuildversion);
            return Function.GetReturnsAsFloat();
        }

        public static float GetBuildNumber()
        {
            Function.Call(ScriptNames.FunctionList.getbuildnumber);
            return Function.GetReturnsAsFloat();
        }

        public static int GetSystemTime()
        {
            Function.Call(ScriptNames.FunctionList.getsystemtime);
            return Function.GetReturnsAsInt();
        }

        public static void CreatePrintChannel(string channel)
        {
            Function.Call(ScriptNames.FunctionList.createprintchannel, channel);
        }

        public static string GetDvar(string dvar)
        {
            Function.Call(ScriptNames.FunctionList.getdvar, dvar);
            return Function.GetReturnsAsString();
        }

        public static float GetDvarFloat(string dvar)
        {
            Function.Call(ScriptNames.FunctionList.getdvarfloat, dvar);
            return Function.GetReturnsAsFloat();
        }

        public static int GetDvarInt(string dvar)
        {
            Function.Call(ScriptNames.FunctionList.getdvarint, dvar);
            return Function.GetReturnsAsInt();
        }

        public static void SetDvar(string dvar, Parameter value)
        {
            Function.Call(ScriptNames.FunctionList.setdvar, dvar, value);
        }

        public static void SetDynamicDvar(string dvar, Parameter value)
        {
            Function.Call(ScriptNames.FunctionList.setdynamicdvar, dvar, value);
        }

        public static void SetDvarIfUninitialized(string dvar, Parameter value)
        {
            Function.Call(ScriptNames.FunctionList.setdvarifuninitialized, dvar, value);
        }

        public static void SetDevDvar(string dvar, Parameter value)
        {
            Function.Call(ScriptNames.FunctionList.setdevdvar, dvar, value);
        }

        public static void SetDevDvarIfUninitialized(string dvar, Parameter value)
        {
            Function.Call(ScriptNames.FunctionList.setdevdvarifuninitialized, dvar, value);
        }

        public static Vector3 GetDvarVector(string dvar)
        {
            Function.Call(ScriptNames.FunctionList.getdvarvector, dvar);
            return Function.GetReturnsAsVector3();
        }
    }
}
