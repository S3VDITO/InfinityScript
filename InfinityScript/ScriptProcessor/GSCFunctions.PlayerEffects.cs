﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Player-local visual/audio effects and profile data.
    public static partial class GSCFunctions
    {
        public static void LerpViewAngleClamp(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.lerpviewangleclamp);
        }

        public static void SetViewAngleResistance(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setviewangleresistance);
        }

        public static void ThermalVisionOn(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.thermalvisionon);
        }

        public static void ThermalVisionOff(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.thermalvisionoff);
        }

        public static void ThermalVisionFOFOverlayOn(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.thermalvisionfofoverlayon);
        }

        public static void ThermalVisionFOFOverlayOff(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.thermalvisionfofoverlayoff);
        }

        public static void AutospotOverlayOn(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.autospotoverlayon);
        }

        public static void AutospotOverlayOff(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.autospotoverlayoff);
        }

        public static void ForceUseHintOn(this Entity entity, string hint)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.forceusehinton, hint);
        }

        public static void ForceUseHintOff(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.forceusehintoff);
        }

        public static Entity MakeSoft(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.makesoft);
            return Function.GetReturnsAsEntity();
        }

        public static Entity MakeHard(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.makehard);
            return Function.GetReturnsAsEntity();
        }

        public static void WillNeverChange(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.willneverchange);
        }

        public static void SetStance(this Entity entity, string stance)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setstance, stance);
        }

        public static void StunPlayer(this Entity entity, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.stunplayer, time);
        }

        public static void FadeOutShellShock(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.fadeoutshellshock);
        }

        public static void SetMotionBlurMoveScale(this Entity entity, float scale)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setmotionblurmovescale, scale);
        }

        public static void SetMotionBlurTurnScale(this Entity entity, float scale)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setmotionblurturnscale, scale);
        }

        public static void SetMotionBlurZoomScale(this Entity entity, float scale)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setmotionblurzoomscale, scale);
        }

        public static string GetPlayerSetting(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getplayersetting);
            return Function.GetReturnsAsString();
        }

        public static string GetLocalPlayerProfileData(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getlocalplayerprofiledata);
            return Function.GetReturnsAsString();
        }

        public static void SetLocalPlayerProfileData(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setlocalplayerprofiledata);
        }

        public static void RemoteCameraSoundscapeOn(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.remotecamerasoundscapeon);
        }

        public static void RemoteCameraSoundscapeOff(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.remotecamerasoundscapeoff);
        }

        public static void RadarJamOn(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.radarjamon);
        }

        public static void RadarJamOff(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.radarjamoff);
        }

        public static void SetMotionTrackerVisible(this Entity entity, bool visible)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setmotiontrackervisible, visible);
        }

        public static bool GetMotionTrackerVisible(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getmotiontrackervisible);
            return Function.GetReturnsAsBool();
        }
    }
}
