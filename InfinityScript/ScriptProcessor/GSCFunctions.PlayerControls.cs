﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static bool AdsButtonPressed(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.adsbuttonpressed);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void AllowAds(this Entity entity, bool ads)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.allowads, ads);
        }

        public static void AllowJump(this Entity entity, bool jump)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.allowjump, jump);
        }

        public static void AllowSprint(this Entity entity, bool sprint)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.allowsprint, sprint);
        }

        public static bool AnyAmmoForWeaponModes(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.anyammoforweaponmodes, weapon);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool AttackButtonPressed(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.attackbuttonpressed);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool ButtonPressed(this Entity entity, string key)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.buttonpressed, key);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void ClearPerks(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.clearperks);
        }

        public static void DeactivateChannelVolumes(this Entity entity, string priority, int fade)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.deactivatechannelvolumes, priority, fade);
        }

        public static void DeactivateReverb(this Entity entity, string priority, int fade)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.deactivatereverb, priority, fade);
        }

        public static bool FragButtonPressed(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.fragbuttonpressed);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void FreezeControls(this Entity entity, bool state)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.freezecontrols, state);
        }

        public static string GetCurrentOffhand(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getcurrentoffhand);
            return (string)Function.GetReturns();
        }

        public static string GetCurrentWeapon(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getcurrentweapon);
            return (string)Function.GetReturns();
        }

        public static int GetCurrentWeaponClipAmmo(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getcurrentweaponclipammo);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static float GetFractionMaxAmmo(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getfractionmaxammo, weapon);
            return (float)Function.GetReturns();
        }

        public static float GetFractionStartAmmo(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getfractionstartammo, weapon);
            return (float)Function.GetReturns();
        }

        public static Vector3 GetNormalizedMovement(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getnormalizedmovement);
            return (Vector3)Function.GetReturns();
        }

        public static Vector3 GetNormalizedCameraMovement(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getnormalizedcameramovement);
            return (Vector3)Function.GetReturns();
        }

        public static string GetOffhandSecondaryClass(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getoffhandsecondaryclass);
            return (string)Function.GetReturns();
        }

        public static Vector3 GetPlayerAngles(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getplayerangles);
            return (Vector3)Function.GetReturns();
        }

        public static string GetStance(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getstance);
            return (string)Function.GetReturns();
        }

        public static Vector3 GetVelocity(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getvelocity);
            return (Vector3)Function.GetReturns();
        }

        public static int GetWeaponAmmoClip(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getweaponammoclip, weapon);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static int GetWeaponAmmoStock(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getweaponammostock, weapon);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static Entity GetWeaponsList(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getweaponslist);
            return (Entity)Function.GetReturns();
        }

        public static Entity GetWeaponsListAll(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getweaponslistall);
            return (Entity)Function.GetReturns();
        }

        public static Entity GetWeaponsListPrimaries(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getweaponslistprimaries);
            return (Entity)Function.GetReturns();
        }

        public static Entity GetWeaponsListOffhands(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getweaponslistoffhands);
            return (Entity)Function.GetReturns();
        }

        public static Entity GetWeaponsListItems(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getweaponslistitems);
            return (Entity)Function.GetReturns();
        }

        public static Entity GetWeaponsListExclusives(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getweaponslistexclusives);
            return (Entity)Function.GetReturns();
        }

        public static void GiveMaxAmmo(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.givemaxammo, weapon);
        }

        public static void GiveStartAmmo(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.givestartammo, weapon);
        }

        public static void GiveWeapon(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.giveweapon, weapon);
        }

        public static void GiveWeapon(this Entity entity, string weapon, int index)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.giveweapon, weapon, index);
        }

        public static void GiveWeapon(this Entity entity, string weapon, int index, bool akimbo)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.giveweapon, weapon, index, akimbo);
        }

        public static bool HasPerk(this Entity entity, string perk)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.hasperk, perk);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool HasWeapon(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.hasweapon, weapon);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsOnGround(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.isonground);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool MeleeButtonPressed(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.meleebuttonpressed);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void NotifyOnPlayerCommand(this Entity entity, string notify, string command)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.notifyonplayercommand, notify, command);
        }

        public static float PlayerAds(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playerads);
            return (float)Function.GetReturns();
        }

        public static void PlayerLinkTo(this Entity player, Entity entity, string tag = "")
        {
            Function.SetEntRef(player.EntRef);
            if (!string.IsNullOrEmpty(tag))
            {
                Function.Call(ScriptNames.FunctionList.playerlinkto, entity, tag);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.playerlinkto, entity);
            }
        }

        public static void PlayerLinkTo(this Entity player, Entity entity, string tag, float viewFraction)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkto, entity, tag, viewFraction);
        }

        public static void PlayerLinkTo(this Entity player, Entity entity, string tag, float viewFraction, int rightArc)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkto, entity, tag, viewFraction, rightArc);
        }

        public static void PlayerLinkTo(this Entity player, Entity entity, string tag, float viewFraction, int rightArc, int leftArc)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkto, entity, tag, viewFraction, rightArc, leftArc);
        }

        public static void PlayerLinkTo(this Entity player, Entity entity, string tag, float viewFraction, int rightArc, int leftArc, int topArc)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkto, entity, tag, viewFraction, rightArc, leftArc, topArc);
        }

        public static void PlayerLinkTo(this Entity player, Entity entity, string tag, float viewFraction, int rightArc, int leftArc, int topArc, int bottomArc)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkto, entity, tag, viewFraction, rightArc, leftArc, topArc, bottomArc);
        }

        public static void PlayerLinkTo(this Entity player, Entity entity, string tag, float viewFraction, int rightArc, int leftArc, int topArc, int bottomArc, bool collide)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkto, entity, tag, viewFraction, rightArc, leftArc, topArc, bottomArc, collide);
        }

        public static void PlayerLinkToAbsolute(this Entity player, Entity entity, string tag = "")
        {
            Function.SetEntRef(player.EntRef);
            if (!string.IsNullOrEmpty(tag))
            {
                Function.Call(ScriptNames.FunctionList.playerlinktoabsolute, entity, tag);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.playerlinktoabsolute, entity);
            }
        }

        public static void PlayerLinkToDelta(this Entity player, Entity entity, string tag = "")
        {
            Function.SetEntRef(player.EntRef);
            if (!string.IsNullOrEmpty(tag))
            {
                Function.Call(ScriptNames.FunctionList.playerlinktodelta, entity, tag);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.playerlinktodelta, entity);
            }
        }

        public static void PlayerLinkToDelta(this Entity player, Entity entity, string tag, float viewFraction)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinktodelta, entity, tag, viewFraction);
        }

        public static void PlayerLinkToDelta(this Entity player, Entity entity, string tag, float viewFraction, int rightArc)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinktodelta, entity, tag, viewFraction, rightArc);
        }

        public static void PlayerLinkToDelta(this Entity player, Entity entity, string tag, float viewFraction, int rightArc, int leftArc)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinktodelta, entity, tag, viewFraction, rightArc, leftArc);
        }

        public static void PlayerLinkToDelta(this Entity player, Entity entity, string tag, float viewFraction, int rightArc, int leftArc, int topArc)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinktodelta, entity, tag, viewFraction, rightArc, leftArc, topArc);
        }

        public static void PlayerLinkToDelta(this Entity player, Entity entity, string tag, float viewFraction, int rightArc, int leftArc, int topArc, int bottomArc)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinktodelta, entity, tag, viewFraction, rightArc, leftArc, topArc, bottomArc);
        }

        public static void PlayerLinkToDelta(this Entity player, Entity entity, string tag, float viewFraction, int rightArc, int leftArc, int topArc, int bottomArc, bool collide)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinktodelta, entity, tag, viewFraction, rightArc, leftArc, topArc, bottomArc, collide);
        }

        public static void PlayLocalSound(this Entity entity, string sound)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playlocalsound, sound);
        }

        public static void ResetSpreadOverride(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.resetspreadoverride);
        }

        public static bool SecondaryOffhandButtonPressed(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.secondaryoffhandbuttonpressed);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void SetActionSlot(this Entity entity, int slot, string option, string weapon = "")
        {
            Function.SetEntRef(entity.EntRef);
            if (!string.IsNullOrEmpty(weapon))
            {
                Function.Call(ScriptNames.FunctionList.setactionslot, slot, option, weapon);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.setactionslot, slot, option);
            }
        }

        public static void SetChannelVolumes(this Entity entity, string priority, string shockName, float fade = 0.0f)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setchannelvolumes, priority, shockName, fade);
        }

        public static void SetClientDvar(this Entity entity, string dvar, Parameter value)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setclientdvar, dvar, value);
        }

        public static void SetClientDvars(this Entity entity, string dvar, Parameter value, params Parameter[] additionalValues)
        {
            List<Parameter> parametersArray = new List<Parameter>()
            {
                dvar,
                value,
            };
            parametersArray = parametersArray.Concat(additionalValues).ToList();

            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setclientdvars, parametersArray.ToArray());
        }

        public static void SetDepthOfField(this Entity entity, int nearStart, int nearEnd, int farStart, int farEnd, float nearBlur, float farBlur)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setdepthoffield, nearStart, nearEnd, farStart, farEnd, nearBlur, farBlur);
        }

        public static void SetMoveSpeedScale(this Entity entity, float scale)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setmovespeedscale, scale);
        }

        public static void SetOffhandSecondaryClass(this Entity entity, string name)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setoffhandsecondaryclass, name);
        }

        public static void SetOrigin(this Entity entity, Vector3 origin)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setorigin, origin);
        }

        public static void SetPerk(this Entity entity, string perk)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setperk, perk);
        }

        public static void SetPerk(this Entity entity, string perk, bool codePerk)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setperk, perk, codePerk);
        }

        public static void SetPerk(this Entity entity, string perk, bool codePerk, bool useSlot)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setperk, perk, codePerk, useSlot);
        }

        public static void SetPlayerAngles(this Entity entity, Vector3 angles)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setplayerangles, angles);
        }

        public static void SetReverb(this Entity entity, string priority, string roomType, float dryLevel = 0.0f, float wetLevel = 0.0f, float fade = 0.0f)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setreverb, priority, roomType, dryLevel, wetLevel, fade);
        }

        public static void SetSpreadOverride(this Entity entity, int spread)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setspreadoverride, spread);
        }

        public static void SetVelocity(this Entity entity, Vector3 velocity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setvelocity, velocity);
        }

        public static void SetViewModel(this Entity entity, string viewmodel)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setviewmodel, viewmodel);
        }

        public static void SetViewModelDepthOfField(this Entity entity, float start, float end)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setviewmodeldepthoffield, start, end);
        }

        public static void SetWeaponAmmoClip(this Entity entity, string weapon, int ammo)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setweaponammoclip, weapon, ammo);
        }

        public static void SetWeaponAmmoStock(this Entity entity, string weapon, int ammo)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setweaponammostock, weapon, ammo);
        }

        public static void ShellShock(this Entity entity, string shellshock, float duration)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.shellshock, shellshock, duration);
        }

        public static void ShellShock(this Entity entity, string shellshock, float duration, bool overrideCheat)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.shellshock, shellshock, duration, overrideCheat);
        }

        public static void StopLocalSound(this Entity entity, string sound)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.stoplocalsound, sound);
        }

        public static void StopShellShock(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.stopshellshock);
        }

        public static void SwitchToOffhand(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.switchtooffhand);
        }

        public static void SwitchToWeapon(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.switchtoweapon, weapon);
        }

        public static void SwitchToWeaponImmediate(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.switchtoweaponimmediate, weapon);
        }

        public static void TakeAllWeapons(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.takeallweapons);
        }

        public static void TakeWeapon(this Entity entity, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.takeweapon, weapon);
        }

        public static void UnSetPerk(this Entity entity, string perk, bool useSlot = true)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.unsetperk, perk, useSlot);
        }

        public static bool UseButtonPressed(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.usebuttonpressed);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void ViewKick(this Entity entity, int force, Vector3 source)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.viewkick, force, source);
        }

        public static void WeaponLockFinalize(this Entity player, Entity entity)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.weaponlockfinalize, entity);
        }

        public static void WeaponLockFree(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.weaponlockfree);
        }

        public static void WeaponLockNoClearance(this Entity entity, bool noClearance)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.weaponlocknoclearance, noClearance);
        }

        public static void WeaponLockStart(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.weaponlockstart);
        }

        public static void WeaponLockTargetTooClose(this Entity entity, bool tooClose)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.weaponlocktargettooclose, tooClose);
        }
    }
}
