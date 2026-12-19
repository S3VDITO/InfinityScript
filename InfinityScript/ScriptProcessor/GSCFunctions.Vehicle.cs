﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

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
            return (string)Function.GetReturns();
        }

        public static bool CanSpawnTurret()
        {
            Function.Call(ScriptNames.FunctionList.canspawnturret);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsDefined(Parameter variable)
        {
            Function.Call(ScriptNames.FunctionList.isdefined, variable);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsString(Parameter variable)
        {
            Function.Call(ScriptNames.FunctionList.isstring, variable);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static Array GetArrayKeys(Array array)
        {
            throw new NotImplementedException();
        }

        public static string GetFirstArrayKey(Array array)
        {
            throw new NotImplementedException();
        }

        public static string GetNextArrayKey(Array array, int index)
        {
            throw new NotImplementedException();
        }

        public static Entity[] SortByDistance(Entity[] arrayEnts, Entity originEnt)
        {
            return arrayEnts.OrderBy(ent => ent.Origin.DistanceTo(originEnt.Origin)).ToArray();
        }
    }
}
