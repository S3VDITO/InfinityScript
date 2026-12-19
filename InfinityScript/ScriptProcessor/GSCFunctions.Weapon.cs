﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static int GetAmmoCount(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getammocount, weapon);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static string GetWeaponModel(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.getweaponmodel, weapon);
            return (string)Function.GetReturns();
        }

        public static string GetWeaponModel(string weapon, int variant)
        {
            Function.Call(ScriptNames.FunctionList.getweaponmodel, weapon, variant);
            return (string)Function.GetReturns();
        }

        public static int GetWeaponHideTags(string weapon, int variant = 0)
        {
            Function.Call(ScriptNames.FunctionList.getweaponhidetags, weapon, variant);
            return (int)Function.GetReturns();
        }

        public static bool IsWeaponClipOnly(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.isweaponcliponly, weapon);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsWeaponDetonationTimed(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.isweapondetonationtimed, weapon);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void ItemWeaponSetAmmo(this Entity entity, int clipAmmo, int reserveAmmo)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.itemweaponsetammo, clipAmmo, reserveAmmo);
        }

        public static void ItemWeaponSetAmmo(this Entity entity, int clipAmmo, int reserveAmmo, int altWeapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.itemweaponsetammo, clipAmmo, reserveAmmo, altWeapon);
        }

        public static Entity MagicBullet(string weapon, Vector3 start, Vector3 end, Entity owner = null)
        {
            if (owner != null)
            {
                Function.Call(ScriptNames.FunctionList.magicbullet, weapon, start, end, owner);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.magicbullet, weapon, start, end);
            }

            return (Entity)Function.GetReturns();
        }

        public static string WeaponAltWeaponName(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponaltweaponname, weapon);
            return (string)Function.GetReturns();
        }

        public static string WeaponClass(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponclass, weapon);
            return (string)Function.GetReturns();
        }

        public static int WeaponClipSize(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponclipsize, weapon);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static float WeaponFireTime(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponfiretime, weapon);
            return (float)Function.GetReturns();
        }

        public static string WeaponInventoryType(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponinventorytype, weapon);
            return (string)Function.GetReturns();
        }

        public static bool WeaponIsBoltAction(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponisboltaction, weapon);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool WeaponIsSemiAutomatic(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponissemiauto, weapon);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static int WeaponMaxAmmo(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponmaxammo, weapon);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static int WeaponStartAmmo(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponstartammo, weapon);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static string WeaponType(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weapontype, weapon);
            return (string)Function.GetReturns();
        }

        public static void KC_RegWeaponForFxRemoval(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.regweaponforfxremoval, weapon);
        }

        public static Array GetWeaponHideTags(string weapon)
        {
            throw new NotImplementedException();
        }

        public static bool WeaponIsAuto(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponisauto, weapon);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool WeaponInheritsPerks(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponinheritsperks, weapon);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static int WeaponBurstCount(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponburstcount, weapon);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static bool WeaponHasThermalScope(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.weaponhasthermalscope, weapon);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static string GetWeaponFlashTag(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.getweaponflashtagname, weapon);
            return (string)Function.GetReturns();
        }

        public static void AttachPath(this Entity vehicle, Entity node)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.attachpath, node);
        }

        public static void ClearGoalYaw(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.cleargoalyaw);
        }

        public static void ClearLookAtEnt(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.clearlookatent);
        }

        public static void ClearTargetYaw(this Entity vehicle)
        {
            Function.SetEntRef(vehicle.EntRef);
            Function.Call(ScriptNames.FunctionList.cleartargetyaw);
        }
    }
}
