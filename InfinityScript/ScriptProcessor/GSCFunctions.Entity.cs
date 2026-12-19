﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static void Delete(this Entity entity)
        {
            if (!Utilities.IsEntityDefined(entity))
            {
                return;
            }

            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.delete);
        }

        public static void Detonate(this Entity entity, Entity newAttacker = null)
        {
            Function.SetEntRef(entity.EntRef);
            if (newAttacker == null)
            {
                Function.Call(ScriptNames.FunctionList.detonate);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.detonate, newAttacker);
            }
        }

        public static void DisableAimAssist(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.disableaimassist);
        }

        public static void EnableAimAssist(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.enableaimassist);
        }

        public static Entity GetEnt(string name, string key)
        {
            Function.Call(ScriptNames.FunctionList.getent, name, key);
            return (Entity)Function.GetReturns();
        }

        public static Entity[] GetEntArray(string name = "", string key = "")
        {
            Func<Entity, string> getValue;

            switch (key)
            {
                case "targetname":
                    getValue = ent => ent.TargetName;
                    break;
                case "target":
                    getValue = ent => ent.Target;
                    break;
                case "classname":
                    getValue = ent => ent.Classname;
                    break;
                default:
                    return new Entity[0];
            }

            List<Entity> ents = new List<Entity>();
            for (int i = 0; i < 2048; i++)
            {
                Entity ent = Entity.GetEntity(i);

                if (getValue(ent) == name)
                {
                    ents.Add(ent);
                }
            }

            return ents.ToArray();
        }

        public static Entity GetEntByNum(int entNum)
        {
            Function.Call(ScriptNames.FunctionList.getentbynum, entNum);
            return (Entity)Function.GetReturns();
        }

        public static int GetEntityNumber(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getentitynumber);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static int GetNormalHealth(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getnormalhealth);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static Vector3 GetOrigin(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getorigin);
            return (Vector3)Function.GetReturns();
        }

        public static void Hide(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.hide);
        }

        public static void HidePart(this Entity entity, string tag, string model = "")
        {
            Function.SetEntRef(entity.EntRef);
            if (!string.IsNullOrEmpty(model))
            {
                Function.Call(ScriptNames.FunctionList.hidepart, tag, model);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.hidepart, tag);
            }
        }

        public static bool IsTouching(this Entity ent, Entity entity)
        {
            Function.SetEntRef(ent.EntRef);
            Function.Call(ScriptNames.FunctionList.istouching, entity);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void LaserOff(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.laseroff);
        }

        public static void LaserOn(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.laseron);
        }

        public static void LinkTo(this Entity ent, Entity entity, string tag = "", Vector3? originOffset = null, Vector3? anglesOffset = null)
        {
            Function.SetEntRef(ent.EntRef);
            if (string.IsNullOrEmpty(tag))
            {
                Function.Call(ScriptNames.FunctionList.linkto, entity);
            }
            else
            {
                if (!string.IsNullOrEmpty(tag) && !originOffset.HasValue)
                {
                    Function.Call(ScriptNames.FunctionList.linkto, entity, tag);
                }
                else
                {
                    if (!originOffset.HasValue)
                    {
                        return;
                    }

                    if (!originOffset.HasValue)
                    {
                        originOffset = new Vector3?(Vector3.Zero);
                    }

                    if (!anglesOffset.HasValue)
                    {
                        anglesOffset = new Vector3?(Vector3.Zero);
                    }

                    Function.Call(ScriptNames.FunctionList.linkto, entity, tag, originOffset.HasValue ? (Parameter)originOffset.GetValueOrDefault() : null, anglesOffset.HasValue ? (Parameter)anglesOffset.GetValueOrDefault() : null);
                }
            }
        }

        public static void LocalToWorldCoords(this Entity entity, Vector3 localCoord)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.localtoworldcoords, localCoord);
        }

        public static int SetContents(this Entity entity, int contents)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setcontents, contents);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static void SetCursorHint(this Entity entity, string hint)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setcursorhint, hint);
        }

        public static void SetHintString(this Entity entity, string hint)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.sethintstring, hint);
        }

        public static void SetModel(this Entity entity, string model)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setmodel, model);
        }

        public static void SetNormalHealth(this Entity entity, int health)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setnormalhealth, health);
        }

        public static void Show(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.show);
        }

        public static void ShowAllParts(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.showallparts);
        }

        public static void ShowPart(this Entity entity, string tag, string model = "")
        {
            Function.SetEntRef(entity.EntRef);
            if (!string.IsNullOrEmpty(model))
            {
                Function.Call(ScriptNames.FunctionList.showpart, tag, model);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.showpart, tag);
            }
        }

        public static void ShowToPlayer(this Entity entity, Entity player)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.showtoplayer, player);
        }

        public static void Unlink(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.unlink);
        }

        public static void UseBy(this Entity entity, Entity player)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.useby, player);
        }

        public static void UseTriggerRequireLookAt(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.usetriggerrequirelookat);
        }

        public static void PlayFX(this Entity entity, int effect, Vector3 position, Vector3? forward = null, Vector3? up = null)
        {
            Function.SetEntRef(entity.EntRef);
            if (forward.HasValue && up.HasValue)
            {
                Function.Call(ScriptNames.FunctionList.target_playfx, effect, position, forward.HasValue ? (Parameter)forward.GetValueOrDefault() : null, up.HasValue ? (Parameter)up.GetValueOrDefault() : null);
            }
            else if (forward.HasValue && !up.HasValue)
            {
                Function.Call(ScriptNames.FunctionList.target_playfx, effect, position, forward.HasValue ? (Parameter)forward.GetValueOrDefault() : null);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.target_playfx, effect, position);
            }
        }

        public static Entity DropScavengerBag(this Entity entity, string item)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.dropscavengerbag, item);
            return (Entity)Function.GetReturns();
        }

        public static void Attach(this Entity entity, string model, string tag = "", bool ignoreCollision = false)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.attach, model, tag, ignoreCollision);
        }

        public static void Detach(this Entity entity, string model, string tag = "")
        {
            Function.SetEntRef(entity.EntRef);
            if (!string.IsNullOrEmpty(tag))
            {
                Function.Call(ScriptNames.FunctionList.detach, model, tag);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.detach, model);
            }
        }

        public static void DetachAll(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.detachall);
        }

        public static void AttachShieldModel(this Entity entity, string model, string tag)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.attachshieldmodel, model, tag);
        }

        public static void DetachShieldModel(this Entity entity, string model, string tag)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.detachshieldmodel, model, tag);
        }

        public static void MoveShieldModel(this Entity entity, string model, string tag1, string tag2)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.moveshieldmodel, model, tag1, tag2);
        }

        public static int GetAttachSize(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getattachsize);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static string GetAttachModelName(this Entity entity, int index)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getattachmodelname, index);
            return (string)Function.GetReturns();
        }

        public static string GetAttachTagName(this Entity entity, int index)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getattachtagname, index);
            return (string)Function.GetReturns();
        }

        public static bool GetAttachIgnoreCollision(this Entity entity, int index)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getattachignorecollision, index);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void HidePart_AllInstances(this Entity entity, string tag)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.hidepart_allinstances, tag);
        }

        public static void HideAllParts(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.hideallparts);
        }

        public static void LinkToBlendToTag(this Entity ent, Entity entity, string tag)
        {
            Function.SetEntRef(ent.EntRef);
            Function.Call(ScriptNames.FunctionList.linktoblendtotag, entity, tag);
        }

        public static void LinkToBlendToTag(this Entity ent, Entity entity, string tag, Vector3 originOffset, Vector3 anglesOffset)
        {
            Function.SetEntRef(ent.EntRef);
            Function.Call(ScriptNames.FunctionList.linktoblendtotag, entity, tag, originOffset, anglesOffset);
        }

        public static bool IsLinked(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.islinked);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void EnableLinkTo(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.enablelinkto);
        }

        public static void LaserAltViewOn(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.laseraltviewon);
        }

        public static void LaserAltViewOff(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.laseraltviewoff);
        }

        public static void MakeUsable(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.makeusable);
        }

        public static void MakeUnUsable(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.makeunusable);
        }

        public static Vector3 GetEntityVelocity(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getentityvelocity);
            return (Vector3)Function.GetReturns();
        }

        public static void SetTargetEnt(this Entity entity, Entity target)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.settargetent, target);
        }

        public static void SetTargetPos(this Entity entity, Vector3 target)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.settargetpos, target);
        }

        public static void ClearTarget(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.cleartarget);
        }

        public static void SetFlightModeDirect(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setflightmodedirect);
        }

        public static void SetFlightModeTop(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setflightmodetop);
        }

        public static float GetLightIntensity(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getlightintensity);
            return (float)Function.GetReturns();
        }

        public static void SetLightIntensity(this Entity entity, float intensity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setlightintensity, intensity);
        }

        public static void CameraLinkTo(this Entity ent, Entity entity, string tag = "")
        {
            Function.SetEntRef(ent.EntRef);
            if (!string.IsNullOrEmpty(tag))
            {
                Function.Call(ScriptNames.FunctionList.cameralinkto, entity, tag);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.cameralinkto, entity);
            }
        }

        public static void CameraLinkTo(this Entity ent, Entity entity, string tag, Vector3 originOffset, Vector3 anglesOffset)
        {
            Function.SetEntRef(ent.EntRef);
            Function.Call(ScriptNames.FunctionList.cameralinkto, entity, tag, originOffset, anglesOffset);
        }

        public static void CameraUnlink(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.cameraunlink);
        }

        public static void ControlsLinkTo(this Entity ent, Entity entity)
        {
            Function.SetEntRef(ent.EntRef);
            Function.Call(ScriptNames.FunctionList.controlslinkto, entity);
        }

        public static void ControlsUnlink(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.controlsunlink);
        }

        public static void MakeVehicleSolidCapsule(this Entity entity, float xRadius, float zOffset, float zRadius)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.makevehiclesolidcapsule, xRadius, zOffset, zRadius);
        }

        public static void MakeVehicleSolidSphere(this Entity entity, float radius, float zOffset)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.makevehiclesolidsphere, radius, zOffset);
        }

        public static void TransferMarksToNewScriptModel(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.transfermarkstonewscriptmodel);
        }

        public static void CloneBrushModelToScriptModel(this Entity entity, Entity brushModel)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.clonebrushmodeltoscriptmodel, brushModel);
        }

        public static void EnablePlayerUse(this Entity entity, Entity player)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.enableplayeruse, player);
        }

        public static void DisablePlayerUse(this Entity entity, Entity player)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.disableplayeruse, player);
        }

        public static void MakeScrambler(this Entity entity, Entity owner)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.makescrambler, owner);
        }

        public static void MakePortableRadar(this Entity entity, Entity owner)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.makeportableradar, owner);
        }

        public static void MakeTrophySystem(this Entity entity, Entity owner)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.maketrophysystem, owner);
        }

        public static bool IsSpawner(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.isspawner, entity);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void DeleteAttractor(Entity attractor)
        {
            Function.Call(ScriptNames.FunctionList.deleteattractor, attractor);
        }

        public static void SetThermalBodyMaterial(string body)
        {
            Function.Call(ScriptNames.FunctionList.setthermalbodymaterial, body);
        }

        public static Entity GetMissileOwner(Entity explosive)
        {
            Function.Call(ScriptNames.FunctionList.getmissileowner, explosive);
            return (Entity)Function.GetReturns();
        }

        public static Entity GetGlass(string name)
        {
            Function.Call(ScriptNames.FunctionList.getglass, name);
            return (Entity)Function.GetReturns();
        }

        public static Entity GetGlassArray(string name)
        {
            Function.SetEntRef(-1);
            Function.Call(ScriptNames.FunctionList.getglassarray, name);
            return (Entity)Function.GetReturns();
        }

        public static Vector3 GetGlassOrigin(int glass)
        {
            Function.Call(ScriptNames.FunctionList.getglassorigin, glass);
            return (Vector3)Function.GetReturns();
        }

        public static bool IsGlassDestroyed(int glass)
        {
            Function.Call(ScriptNames.FunctionList.isglassdestroyed, glass);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void DestroyGlass(int glass)
        {
            Function.Call(ScriptNames.FunctionList.destroyglass, glass);
        }

        public static void DeleteGlass(int glass)
        {
            Function.Call(ScriptNames.FunctionList.deleteglass, glass);
        }

        public static int GetEntChannelsCount(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getentchannelscount, entity);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static string GetEntChannelName(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getentchannelname, entity);
            return (string)Function.GetReturns();
        }

        public static void SetScriptMoverInKillcam(this Entity mover, string type)
        {
            Function.SetEntRef(mover.EntRef);
            Function.Call(ScriptNames.FunctionList.setscriptmoverinkillcam, type);
        }

        public static void SetDamageState(this Entity entity, int state)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.helicopter_setdamagestate, state);
        }
    }
}
