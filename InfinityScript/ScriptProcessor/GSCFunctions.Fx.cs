﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static int LoadFX(string effect)
        {
            Function.Call(ScriptNames.FunctionList.loadfx, effect);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static void VisionSetNaked(string vision)
        {
            Function.Call(ScriptNames.FunctionList.visionsetnaked, vision);
        }

        public static void VisionSetNaked(string vision, int transitionTime)
        {
            Function.Call(ScriptNames.FunctionList.visionsetnaked, vision, transitionTime);
        }

        public static void VisionSetNight(string vision)
        {
            Function.Call(ScriptNames.FunctionList.visionsetnight, vision);
        }

        public static void VisionSetNight(string vision, int transitionTime)
        {
            Function.Call(ScriptNames.FunctionList.visionsetnight, vision, transitionTime);
        }

        public static void PlayFX(int effect, Vector3 position, Vector3? forward = null, Vector3? up = null)
        {
            if (forward.HasValue && up.HasValue)
            {
                Function.Call(ScriptNames.FunctionList.playfx, effect, position, forward.HasValue ? (Parameter)forward.GetValueOrDefault() : null, up.HasValue ? (Parameter)up.GetValueOrDefault() : null);
            }
            else if (forward.HasValue && !up.HasValue)
            {
                Function.Call(ScriptNames.FunctionList.playfx, effect, position, forward.HasValue ? (Parameter)forward.GetValueOrDefault() : null);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.playfx, effect, position);
            }
        }

        public static Entity PlayFX_Ret(int effect, Vector3 position, Vector3? forward = null, Vector3? up = null)
        {
            if (forward.HasValue && up.HasValue)
            {
                Function.Call(ScriptNames.FunctionList.playfx, effect, position, forward.HasValue ? (Parameter)forward.GetValueOrDefault() : null, up.HasValue ? (Parameter)up.GetValueOrDefault() : null);
            }
            else if (forward.HasValue && !up.HasValue)
            {
                Function.Call(ScriptNames.FunctionList.playfx, effect, position, forward.HasValue ? (Parameter)forward.GetValueOrDefault() : null);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.playfx, effect, position);
            }

            return (Entity)Function.GetReturns();
        }

        public static void PlayFXOnTag(int effect, Entity entity, string tag)
        {
            Function.Call(ScriptNames.FunctionList.playfxontag, effect, entity, tag);
        }

        public static void StopFXOnTag(int effect, Entity entity, string tag)
        {
            Function.Call(ScriptNames.FunctionList.stopfxontag, effect, entity, tag);
        }

        public static void PlayFXOnTagForClients(int effect, Entity entity, string tag, Entity client)
        {
            Function.Call(ScriptNames.FunctionList.playfxontagforclients, effect, entity, tag, client);
        }

        public static void VisionSetMissileCam(string vision)
        {
            Function.Call(ScriptNames.FunctionList.visionsetmissilecam, vision);
        }

        public static void VisionSetMissileCam(string vision, float fade)
        {
            Function.Call(ScriptNames.FunctionList.visionsetmissilecam, vision, fade);
        }

        public static void VisionSetThermal(string vision)
        {
            Function.Call(ScriptNames.FunctionList.visionsetthermal, vision);
        }

        public static void VisionSetThermal(string vision, float fade)
        {
            Function.Call(ScriptNames.FunctionList.visionsetthermal, vision, fade);
        }

        public static void VisionSetPain(string vision)
        {
            Function.Call(ScriptNames.FunctionList.visionsetpain, vision);
        }

        public static void VisionSetPain(string vision, float fade)
        {
            Function.Call(ScriptNames.FunctionList.visionsetpain, vision, fade);
        }

        public static void SetBlurForPlayer(this Entity entity, float blur, float time)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setblurforplayer, blur, time);
        }

        public static Entity PlayLoopedFX(int effect, float time, Vector3 origin, int offset = 0, Vector3? forward = null, Vector3? up = null)
        {
            if (!forward.HasValue && !up.HasValue)
            {
                Function.Call(ScriptNames.FunctionList.playloopedfx, effect, time, origin, offset);
            }
            else if (!up.HasValue)
            {
                Function.Call(ScriptNames.FunctionList.playloopedfx, effect, time, origin, offset, forward.HasValue ? (Parameter)forward.GetValueOrDefault() : null);
            }
            else if (!forward.HasValue)
            {
                Function.Call(ScriptNames.FunctionList.playloopedfx, effect, time, origin, offset, forward.HasValue ? (Parameter)forward.GetValueOrDefault() : null, up.HasValue ? (Parameter)up.GetValueOrDefault() : null);
            }

            return (Entity)Function.GetReturns();
        }

        public static Entity SpawnFX(int effect, Vector3 position)
        {
            Function.Call(ScriptNames.FunctionList.spawnfx, effect, position);
            return (Entity)Function.GetReturns();
        }

        public static Entity SpawnFX(int effect, Vector3 position, Vector3 forward)
        {
            Function.Call(ScriptNames.FunctionList.spawnfx, effect, position, forward);
            return (Entity)Function.GetReturns();
        }

        public static Entity SpawnFX(int effect, Vector3 position, Vector3 forward, Vector3 up)
        {
            Function.Call(ScriptNames.FunctionList.spawnfx, effect, position, forward, up);
            return (Entity)Function.GetReturns();
        }

        public static void TriggerFX(Entity effect)
        {
            Function.Call(ScriptNames.FunctionList.triggerfx, effect);
        }

        public static void TriggerFX(Entity effect, float when)
        {
            Function.Call(ScriptNames.FunctionList.triggerfx, effect, when);
        }
    }
}
