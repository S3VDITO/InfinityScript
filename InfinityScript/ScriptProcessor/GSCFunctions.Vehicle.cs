﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Vehicle entity queries.
    public static partial class GSCFunctions
    {
        public static void DriveVehicleAndControlTurret(this Entity entity, Entity vehicle)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.drivevehicleandcontrolturret, vehicle);
        }

        public static void DriveVehicleAndControlTurretOff(this Entity entity, Entity vehicle)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.drivevehicleandcontrolturretoff, vehicle);
        }

        public static string GetMode(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getmode);
            return Function.GetReturnsAsString();
        }

        public static bool CanSpawnTurret()
        {
            Function.Call(ScriptNames.FunctionList.canspawnturret);
            return Function.GetReturnsAsBool();
        }

        public static bool IsDefined(Parameter variable)
        {
            Function.Call(ScriptNames.FunctionList.isdefined, variable);
            return Function.GetReturnsAsBool();
        }

        public static bool IsString(Parameter variable)
        {
            Function.Call(ScriptNames.FunctionList.isstring, variable);
            return Function.GetReturnsAsBool();
        }

        /// <summary>All keys of <paramref name="array"/> in engine order, as a managed array of values.</summary>
        public static ScriptArray GetArrayKeys(ScriptArray array)
        {
            return ScriptArray.CreateManaged(array.Keys);
        }

        /// <summary>The first key of <paramref name="array"/>; null when empty.</summary>
        public static Parameter GetFirstArrayKey(ScriptArray array)
        {
            IList<Parameter> keys = array.Keys;
            return keys.Count == 0 ? null : keys[0];
        }

        /// <summary>The key following <paramref name="current"/>; null at the end of <paramref name="array"/>.</summary>
        public static Parameter GetNextArrayKey(ScriptArray array, Parameter current)
        {
            IList<Parameter> keys = array.Keys;
            for (int index = 0; index < keys.Count; index++)
            {
                if (current != null && keys[index].InternalValue != null && keys[index].InternalValue.Equals(current.InternalValue))
                {
                    return index + 1 < keys.Count ? keys[index + 1] : null;
                }
            }

            return null;
        }

        public static Entity[] SortByDistance(Entity[] arrayEnts, Entity originEnt)
        {
            return arrayEnts.OrderBy(ent => ent.Origin.DistanceTo(originEnt.Origin)).ToArray();
        }
    }
}
