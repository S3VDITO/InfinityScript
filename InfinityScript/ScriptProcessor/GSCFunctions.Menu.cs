﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // In-game menu open/close helpers.
    public static partial class GSCFunctions
    {
        public static Vector3 AngleClamp180(float angle)
        {
            Function.Call(ScriptNames.FunctionList.angleclamp180, angle);
            return Function.GetReturnsAsVector3();
        }

        public static void OpenPopUpMenu(this Entity entity, string menu)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.openpopupmenu, menu);
        }

        public static void OpenPopUpMenuNoMouse(this Entity entity, string menu)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.openpopupmenunomouse, menu);
        }

        public static void ClosePopUpMenu(this Entity entity, string menu)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.closepopupmenu, menu);
        }

        public static void OpenMenu(this Entity entity, string menu)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.openmenu, menu);
        }

        public static void CloseMenu(this Entity entity, string menu)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.closemenu, menu);
        }

        public static void CloseInGameMenu(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.closeingamemenu);
        }
    }
}
