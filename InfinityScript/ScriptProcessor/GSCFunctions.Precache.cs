﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Asset precaching.
    public static partial class GSCFunctions
    {
        public static void PreCacheHeadIcon(string headicon)
        {
            Function.Call(ScriptNames.FunctionList.precacheheadicon, headicon);
        }

        public static void PreCacheItem(string item)
        {
            Function.Call(ScriptNames.FunctionList.precacheitem, item);
        }

        public static void PreCacheLocationSelector(string material)
        {
            Function.Call(ScriptNames.FunctionList.precachelocationselector, material);
        }

        public static void PreCacheMenu(string menu)
        {
            Function.Call(ScriptNames.FunctionList.precachemenu, menu);
        }

        public static void PreCacheModel(string model)
        {
            Function.Call(ScriptNames.FunctionList.precachemodel, model);
        }

        public static void PreCacheRumble(string rumble)
        {
            Function.Call(ScriptNames.FunctionList.precacherumble, rumble);
        }

        public static void PreCacheShader(string material)
        {
            Function.Call(ScriptNames.FunctionList.precacheshader, material);
        }

        public static void PreCacheShellShock(string shellshock)
        {
            Function.Call(ScriptNames.FunctionList.precacheshellshock, shellshock);
        }

        public static void PreCacheStatusIcon(string icon)
        {
            Function.Call(ScriptNames.FunctionList.precachestatusicon, icon);
        }

        public static void PreCacheString(string text)
        {
            Function.Call(ScriptNames.FunctionList.precachestring, text);
        }

        public static void PreCacheVehicle(string vehicle)
        {
            Function.Call(ScriptNames.FunctionList.precachevehicle, vehicle);
        }
    }
}
