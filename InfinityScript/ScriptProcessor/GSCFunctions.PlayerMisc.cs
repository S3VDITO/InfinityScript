﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static void SetWaterSheeting(this Entity entity, int sheet, int duration)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setwatersheeting, sheet, duration);
        }

        public static void SetWeaponHudIconOverride(this Entity entity, string icon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setweaponhudiconoverride, icon);
        }

        public static string GetWeaponHudIconOverride(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getweaponhudiconoverride);
            return (string)Function.GetReturns();
        }

        public static void SetEMPJammed(this Entity entity, bool jammed)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setempjammed, jammed);
        }

        public static void PlayerSetExpFog(this Entity entity, float startDist, float halfwayDist, Vector3 rgb, float transitionTime)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playersetexpfog, startDist, halfwayDist, rgb.X, rgb.Y, rgb.Z, transitionTime);
        }

        public static bool IsItemUnlocked(this Entity entity, string item)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.isitemunlocked, item);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static Parameter GetPlayerData(this Entity entity, params Parameter[] data)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getplayerdata, data);
            return new Parameter(Function.GetReturns());
        }

        public static void SetPlayerData(this Entity entity, params Parameter[] data)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setplayerdata, data);
        }

        public static bool IsUsingOnlineDataOffline(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.isusingonlinedataoffline);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static int GetRestedTime(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getrestedtime);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static int Send73Command(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.send73command_unk);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static void SendLeaderboards(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.sendleaderboards);
        }

        public static void PlayerForceDeathAnim(this Entity entity, Entity inflictor, string meansOfDeath, string hitLoc, Vector3 direction)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playerforcedeathanim, inflictor, meansOfDeath, hitLoc, direction);
        }

        public static void StartAC130(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.startac130);
        }

        public static void StopAC130(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.stopac130);
        }

        public static bool CanSpawn(this Entity entity, Vector3 origin)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.canspawn, entity, origin);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void IPrintLn(this Entity entity, string message)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.target_iprintln, message);
        }

        public static void IPrintLnBold(this Entity entity, string message)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.target_iprintlnbold, message);
        }

        public static void PlayerHide(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playerhide);
        }

        public static bool IsSplitScreenPlayer(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.issplitscreenplayer);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsSplitScreenPlayerPrimary(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.issplitscreenplayerprimary);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void TrackerUpdate(this Entity entity, string stat, int value)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.trackerupdate, stat, value);
        }

        public static void ThermalDrawEnable(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.thermaldrawenable);
        }

        public static void ThermalDrawDisable(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.thermaldrawdisable);
        }
    }
}
