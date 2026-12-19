﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static float GetPlayerViewHeight(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getplayerviewheight);
            return (float)Function.GetReturns();
        }

        public static string GetCurrentPrimaryWeapon(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getcurrentprimaryweapon);
            return (string)Function.GetReturns();
        }

        public static bool IsDualWielding(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.isdualwielding);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsReloading(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.isreloading);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsSwitchingWeapon(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.isswitchingweapon);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsUsingTurret(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.isusingturret);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static string GetOffhandPrimaryClass(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getoffhandprimaryclass);
            return (string)Function.GetReturns();
        }

        public static void SetOffhandPrimaryClass(this Entity entity, string name)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setoffhandprimaryclass, name);
        }

        public static void DisableOffhandWeapons(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.disableoffhandweapons);
        }

        public static void EnableOffhandWeapons(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.enableoffhandweapons);
        }

        public static void DisableWeaponSwitch(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.disableweaponswitch);
        }

        public static void EnableWeaponSwitch(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.enableweaponswitch);
        }

        public static void DisableUsability(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.disableusability);
        }

        public static void EnableUsability(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.enableusability);
        }

        public static void SetWhizBySpreads(this Entity entity, float x, float y, float z)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setwhizbyspreads, x, y, z);
        }

        public static void SetWhizByRadii(this Entity entity, float x, float y, float z)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setwhizbyradii, x, y, z);
        }

        public static void SetVolMod(this Entity entity, float vol, float overrideVol)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setvolmod, vol, overrideVol);
        }

        public static void SetChannelVolume(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setchannelvolume);
        }

        public static void SetAimSpreadMovementScale(this Entity entity, float scale)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setaimspreadmovementscale, scale);
        }

        public static void SetViewKickScale(this Entity entity, float scale)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setviewkickscale, scale);
        }

        public static float GetViewKickScale(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getviewkickscale);
            return (float)Function.GetReturns();
        }

        public static Array CanPlayerPlaceSentry(this Entity entity)
        {
            throw new NotImplementedException();
        }

        public static Array CanPlayerPlaceTank(this Entity entity)
        {
            throw new NotImplementedException();
        }

        public static void VisionSetNakedForPlayer(this Entity entity, string vision)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.visionsetnakedforplayer, vision);
        }

        public static void VisionSetNakedForPlayer(this Entity entity, string vision, float fade)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.visionsetnakedforplayer, vision, fade);
        }

        public static void VisionSetNightForPlayer(this Entity entity, string vision)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.visionsetnightforplayer, vision);
        }

        public static void VisionSetNightForPlayer(this Entity entity, string vision, float fade)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.visionsetnightforplayer, vision, fade);
        }

        public static void VisionSetMissileCamForPlayer(this Entity entity, string vision)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.visionsetmissilecamforplayer, vision);
        }

        public static void VisionSetMissileCamForPlayer(this Entity entity, string vision, float fade)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.visionsetmissilecamforplayer, vision, fade);
        }

        public static void VisionSetThermalForPlayer(this Entity entity, string vision)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.visionsetthermalforplayer, vision);
        }

        public static void VisionSetThermalForPlayer(this Entity entity, string vision, float fade)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.visionsetthermalforplayer, vision, fade);
        }

        public static void VisionSetPainForPlayer(this Entity entity, string vision)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.visionsetpainforplayer, vision);
        }

        public static void VisionSetPainForPlayer(this Entity entity, string vision, float fade)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.visionsetpainforplayer, vision, fade);
        }

        public static string GetPlayerWeaponModel(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getplayerweaponmodel);
            return (string)Function.GetReturns();
        }

        public static string GetPlayerKnifeModel(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getplayerknifemodel);
            return (string)Function.GetReturns();
        }

        public static void UpdatePlayerModelWithWeapons(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.updateplayermodelwithweapons);
        }

        public static bool CanMantle(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.canmantle);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void ForceMantle(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.forcemantle);
        }

        public static int Player_RecoilScaleOn(this Entity entity, int scale)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.player_recoilscaleon, scale);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static void Player_RecoilScaleOff(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.player_recoilscaleoff);
        }

        public static void VisionSyncWithPlayer(this Entity entity, Entity player)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.visionsyncwithplayer, player);
        }

        public static void SetEnterTime(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setentertime);
        }

        public static string GetGUID(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getguid);
            return (string)Function.GetReturns();
        }

        public static string GetXUID(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getxuid);
            return (string)Function.GetReturns();
        }

        public static bool IsHost(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.ishost);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static Entity GetSpectatingPlayer(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getspectatingplayer);
            return (Entity)Function.GetReturns();
        }

        public static void PredictStreamPos(this Entity entity, Vector3 origin, Vector3 angles)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.predictstreampos, origin, angles);
        }

        public static void SetCardDisplaySlot(this Entity entity, Entity player, int slot)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setcarddisplayslot, player, slot);
        }

        public static void SetCardTitle(this Entity entity, string title)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setcardtitle, title);
        }

        public static void SetCardIcon(this Entity entity, string icon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setcardicon, icon);
        }

        public static void SetCardNamePlate(this Entity entity, string nameplate)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setcardnameplate, nameplate);
        }

        public static void LastStandRevive(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.laststandrevive);
        }

        public static void SetSpectateDefaults(this Entity entity, Vector3 origin, Vector3 angles)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setspectatedefaults, origin, angles);
        }

        public static float GetThirdPersonCrosshairOffset(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getthirdpersoncrosshairoffset);
            return (float)Function.GetReturns();
        }

        public static void DisableWeaponPickup(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.disableweaponpickup);
        }

        public static void EnableWeaponPickup(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.enableweaponpickup);
        }

        public static void PlayerLinkWeaponViewToDelta(this Entity player, Entity entity, string tag, float viewFraction, int rightArc, int leftArc, int topArc, int bottomArc, bool collide)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkweaponviewtodelta, entity, tag, viewFraction, rightArc, leftArc, topArc, bottomArc, collide);
        }

        public static void PlayerLinkWeaponViewToDelta(this Entity player, Entity entity, string tag, float viewFraction, int rightArc, int leftArc, int topArc, int bottomArc)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkweaponviewtodelta, entity, tag, viewFraction, rightArc, leftArc, topArc, bottomArc);
        }

        public static void PlayerLinkWeaponViewToDelta(this Entity player, Entity entity, string tag, float viewFraction, int rightArc, int leftArc, int topArc)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkweaponviewtodelta, entity, tag, viewFraction, rightArc, leftArc, topArc);
        }

        public static void PlayerLinkWeaponViewToDelta(this Entity player, Entity entity, string tag, float viewFraction, int rightArc, int leftArc)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkweaponviewtodelta, entity, tag, viewFraction, rightArc, leftArc);
        }

        public static void PlayerLinkWeaponViewToDelta(this Entity player, Entity entity, string tag, float viewFraction, int rightArc)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkweaponviewtodelta, entity, tag, viewFraction, rightArc);
        }

        public static void PlayerLinkWeaponViewToDelta(this Entity player, Entity entity, string tag, float viewFraction)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkweaponviewtodelta, entity, tag, viewFraction);
        }

        public static void PlayerLinkWeaponViewToDelta(this Entity player, Entity entity, string tag)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkweaponviewtodelta, entity, tag);
        }

        public static void PlayerLinkWeaponViewToDelta(this Entity player, Entity entity)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkweaponviewtodelta, entity);
        }

        public static void PlayerLinkToBlend(this Entity player, Entity entity, string tag = "", float viewFraction = 0.0f, int rightArc = 180, int leftArc = 180, int topArc = 180, int bottomArc = 180, bool collide = false)
        {
            Function.SetEntRef(player.EntRef);
            if (!string.IsNullOrEmpty(tag))
            {
                Function.Call(ScriptNames.FunctionList.playerlinktoblend, entity, tag, viewFraction, rightArc, leftArc, topArc, bottomArc, collide);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.playerlinktoblend, entity);
            }
        }

        public static void PlayerLinkedOffsetEnable(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkedoffsetenable);
        }

        public static void PlayerLinkedOffsetDisable(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkedoffsetdisable);
        }

        public static void PlayerLinkedSetViewZNear(this Entity entity, bool zNear)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkedsetviewznear, zNear);
        }

        public static void PlayerLinkedSetUseBaseAngleForViewClamp(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playerlinkedsetusebaseangleforviewclamp);
        }
    }
}
