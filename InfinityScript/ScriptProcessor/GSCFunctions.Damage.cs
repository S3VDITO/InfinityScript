﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Damage application helpers.
    public static partial class GSCFunctions
    {
        public static void FinishPlayerDamage(this Entity player, Entity inflictor, Entity attacker, int damage, int damageFlags, string meansOfDeath, string weapon, Vector3 point, Vector3 direction, string hitLocation, float offsetTime)
        {
            Function.SetEntRef(player.EntRef);
            if (inflictor == null && attacker != null)
            {
                Function.Call(ScriptNames.FunctionList.finishplayerdamage, string.Empty, attacker, damage, damageFlags, meansOfDeath, weapon, point, direction, hitLocation, offsetTime);
            }
            else if (attacker == null && inflictor != null)
            {
                Function.Call(ScriptNames.FunctionList.finishplayerdamage, inflictor, string.Empty, damage, damageFlags, meansOfDeath, weapon, point, direction, hitLocation, offsetTime);
            }
            else if (attacker == null && inflictor == null)
            {
                Function.Call(ScriptNames.FunctionList.finishplayerdamage, string.Empty, string.Empty, damage, damageFlags, meansOfDeath, weapon, point, direction, hitLocation, offsetTime);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.finishplayerdamage, inflictor, attacker, damage, damageFlags, meansOfDeath, weapon, point, direction, hitLocation, offsetTime);
            }
        }

        public static void GlassRadiusDamage(Vector3 origin, int range, int maxDamage, int minDamage, Entity attacker = null)
        {
            if (attacker == null)
            {
                Function.Call(ScriptNames.FunctionList.glassradiusdamage, origin, range, maxDamage, minDamage);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.glassradiusdamage, origin, range, maxDamage, minDamage, attacker);
            }
        }

        public static void RadiusDamage(Vector3 origin, int range, int maxDamage, int minDamage, Entity attacker = null)
        {
            if (attacker == null)
            {
                Function.Call(ScriptNames.FunctionList.radiusdamage, origin, range, maxDamage, minDamage);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.radiusdamage, origin, range, maxDamage, minDamage, attacker);
            }
        }

        public static void RadiusDamage(this Entity entity, Vector3 origin, int range, int maxDamage, int minDamage, Entity attacker, string meansOfDeath, string weapon)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.target_radiusdamage, origin, range, maxDamage, minDamage, attacker, meansOfDeath, weapon);
        }

        public static void SetCanDamage(this Entity entity, bool canDamage)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setcandamage, canDamage);
        }

        public static void SetCanRadiusDamage(this Entity entity, bool canDamage)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setcanradiusdamage, canDamage);
        }

        public static void SetPlayerIgnoreRadiusDamage(bool ignoreRadiusDamage)
        {
            Function.Call(ScriptNames.FunctionList.setplayerignoreradiusdamage, ignoreRadiusDamage);
        }

        public static bool IsExplosiveDamageMOD(string mod)
        {
            Function.Call(ScriptNames.FunctionList.isexplosivedamagemod, mod);
            return Function.GetReturnsAsBool();
        }

        /// <summary>Splash damage (stock signature: origin, radius, max, min, attacker, mod, weapon).</summary>
        public static void RadiusDamage(Vector3 position, int radius, int maxDamage, int minDamage, Entity attacker, string damageMod, string weapon)
        {
            Function.Call(ScriptNames.FunctionList.radiusdamage, position, radius, maxDamage, minDamage, attacker, damageMod, weapon);
        }
    }
}
