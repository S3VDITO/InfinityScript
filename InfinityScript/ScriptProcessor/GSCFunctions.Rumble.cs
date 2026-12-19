﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Controller rumble.
    public static partial class GSCFunctions
    {
        public static void PlayRumbleLoopOnEntity(this Entity entity, string rumble)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playrumblelooponentity, rumble);
        }

        public static void PlayRumbleLoopOnPosition(string rumble, Vector3 position)
        {
            Function.Call(ScriptNames.FunctionList.playrumblelooponposition, rumble, position);
        }

        public static void PlayRumbleOnEntity(this Entity entity, string rumble)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playrumbleonentity, rumble);
        }

        public static void PlayRumbleOnPosition(string rumble, Vector3 position)
        {
            Function.Call(ScriptNames.FunctionList.playrumbleonposition, rumble, position);
        }

        public static void StopAllRumbles()
        {
            Function.Call(ScriptNames.FunctionList.stopallrumbles);
        }

        public static void StopRumble(this Entity entity, string rumble)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.stoprumble, rumble);
        }
    }
}
