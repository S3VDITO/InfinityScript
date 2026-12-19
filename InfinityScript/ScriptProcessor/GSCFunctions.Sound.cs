﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static Vector3 GetEye(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.geteye);
            return (Vector3)Function.GetReturns();
        }

        public static bool IsAlive(Entity entity)
        {
            Function.Call(ScriptNames.FunctionList.isalive, entity);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsPlayer(Entity entity)
        {
            Function.Call(ScriptNames.FunctionList.isplayer, entity);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void AmbientPlay(string ambient)
        {
            Function.Call(ScriptNames.FunctionList.ambientplay, ambient);
        }

        public static void AmbientPlay(string ambient, float fade)
        {
            Function.Call(ScriptNames.FunctionList.ambientplay, ambient, fade);
        }

        public static void AmbientStop()
        {
            Function.Call(ScriptNames.FunctionList.ambientstop);
        }

        public static void AmbientStop(float fade)
        {
            Function.Call(ScriptNames.FunctionList.ambientstop, fade);
        }

        public static void PlayLoopSound(this Entity entity, string sound)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playloopsound, sound);
        }

        public static void PlaySound(this Entity entity, string sound)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playsound, sound);
        }

        public static void PlaySoundAsMaster(this Entity entity, string sound)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playsoundasmaster, sound);
        }

        public static void PlaySoundToPlayer(this Entity entity, string sound, Entity player)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.playsoundtoplayer, sound, player);
        }

        public static void PlaySoundToTeam(this Entity entity, string sound, string team, Entity ignorePlayer = null)
        {
            Function.SetEntRef(entity.EntRef);
            if (ignorePlayer != null)
            {
                Function.Call(ScriptNames.FunctionList.playsoundtoteam, sound, team, ignorePlayer);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.playsoundtoteam, sound, team);
            }
        }

        public static bool SoundExists(string alias)
        {
            Function.Call(ScriptNames.FunctionList.soundexists, alias);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void StopLoopSound(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.stoploopsound);
        }

        public static void StopSound(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.stopsounds);
        }

        public static void PlaySoundAtPos(Vector3 origin, string sound)
        {
            Function.Call(ScriptNames.FunctionList.playsoundatpos, origin, sound);
        }

        public static void SetAC130Ambience(string ambience)
        {
            Function.Call(ScriptNames.FunctionList.setac130ambience, ambience);
        }
    }
}
