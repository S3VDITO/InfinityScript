﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Trace/bullet/sight queries.
    public static partial class GSCFunctions
    {
        public static ScriptArray BulletTrace(Vector3 start, Vector3 end, bool hitCharacters, Entity ignore)
        {
            Function.Call(ScriptNames.FunctionList.bullettrace, start, end, hitCharacters, ignore);
            return Function.GetReturnsAsScriptArray();
        }

        public static bool BulletTracePassed(Vector3 start, Vector3 end, bool hitCharacters, Entity ignore = null)
        {
            if (ignore != null)
            {
                Function.Call(ScriptNames.FunctionList.bullettracepassed, start, end, hitCharacters, ignore);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.bullettracepassed, start, end, hitCharacters);
            }

            return Function.GetReturnsAsBool();
        }

        public static float DamageConeTrace(this Entity entity, Vector3 origin, Entity ignore = null)
        {
            Function.SetEntRef(entity.EntRef);
            if (ignore != null)
            {
                Function.Call(ScriptNames.FunctionList.damageconetrace, origin, ignore);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.damageconetrace, origin);
            }

            return Function.GetReturnsAsFloat();
        }

        public static Vector3 PhysicsTrace(Vector3 start, Vector3 end)
        {
            Function.Call(ScriptNames.FunctionList.physicstrace, start, end);
            return Function.GetReturnsAsVector3();
        }

        public static Vector3 PlayerPhysicsTrace(Vector3 start, Vector3 end)
        {
            Function.Call(ScriptNames.FunctionList.playerphysicstrace, start, end);
            return Function.GetReturnsAsVector3();
        }

        public static float SightConeTrace(this Entity entity, Vector3 position, Entity ignore = null)
        {
            Function.SetEntRef(entity.EntRef);
            if (ignore != null)
            {
                Function.Call(ScriptNames.FunctionList.sightconetrace, position, ignore);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.sightconetrace, position);
            }

            return Function.GetReturnsAsFloat();
        }

        /// <summary>
        /// Line-of-sight trace with up to 3 ignored entities. NOTE: with more
        /// than 3 entries the call is skipped entirely and the previous
        /// call's return value is reported — a known limitation kept for
        /// compatibility with the original implementation.
        /// </summary>
        public static bool SightTracePassed(Vector3 start, Vector3 end, bool hitCharacters, params Entity[] ignore)
        {
            if (ignore.Length == 0)
            {
                Function.Call(ScriptNames.FunctionList.sighttracepassed, start, end, hitCharacters);
            }
            else if (ignore.Length == 1)
            {
                Function.Call(ScriptNames.FunctionList.sighttracepassed, start, end, hitCharacters, ignore[0]);
            }
            else if (ignore.Length == 2)
            {
                Function.Call(ScriptNames.FunctionList.sighttracepassed, start, end, hitCharacters, ignore[0], ignore[1]);
            }
            else if (ignore.Length == 3)
            {
                Function.Call(ScriptNames.FunctionList.sighttracepassed, start, end, hitCharacters, ignore[0], ignore[1], ignore[2]);
            }

            return Function.GetReturnsAsBool();
        }

        public static float SpawnSightTrace(Entity spawnpoint, Vector3 origin, Vector3 end)
        {
            Function.Call(ScriptNames.FunctionList.spawnsighttrace, spawnpoint, origin, end);
            return Function.GetReturnsAsFloat();
        }

        public static Vector3 PhysicsTraceNormal(Vector3 start, Vector3 end)
        {
            Function.Call(ScriptNames.FunctionList.physicstracenormal, start, end);
            return Function.GetReturnsAsVector3();
        }

        /// <summary>Arithmetic mean of the numeric values in <paramref name="normals"/>; 0 when none decode.</summary>
        public static float AverageNormal(ScriptArray normals)
        {
            float sum = 0;
            int count = 0;
            foreach (Parameter value in normals.Values)
            {
                if (value == null || value.IsNull)
                {
                    continue;
                }

                if (value.Type == VariableType.Float || value.Type == VariableType.Integer)
                {
                    sum += Convert.ToSingle(value.InternalValue);
                    count++;
                }
            }

            return count == 0 ? 0f : sum / count;
        }

        public static bool WorldPointInReticle_Circle(this Entity entity, Vector3 origin, int width, int height)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.worldpointinreticle_circle, origin, width, height);
            return Function.GetReturnsAsBool();
        }

        public static void ClientClaimTrigger(this Entity entity, Entity trigger)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.clientclaimtrigger, trigger);
        }

        public static void ClientReleaseTrigger(this Entity entity, Entity trigger)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.clientreleasetrigger, trigger);
        }

        public static void ReleaseClaimedTrigger(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.releaseclaimedtrigger);
        }

        public static void ClearTargetEntity(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.cleartargetentity);
        }
    }
}
