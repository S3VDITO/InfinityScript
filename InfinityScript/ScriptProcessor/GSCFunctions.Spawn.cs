﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static void PlaceSpawnPoint(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.placespawnpoint);
        }

        public static bool PositionWouldTelefrag(Vector3 position)
        {
            Function.Call(ScriptNames.FunctionList.positionwouldtelefrag, position);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static Entity Spawn(string classname, Vector3 origin)
        {
            Function.Call(ScriptNames.FunctionList.spawn, classname, origin);
            return (Entity)Function.GetReturns();
        }

        public static Entity Spawn(string classname, Vector3 origin, int flags, int radius, int height)
        {
            Function.Call(ScriptNames.FunctionList.spawn, classname, origin, flags, radius, height);
            return (Entity)Function.GetReturns();
        }

        public static Entity SpawnStruct()
        {
            Function.Call(ScriptNames.FunctionList.spawnstruct);
            return (Entity)Function.GetReturns();
        }

        public static Entity SpawnTurret(string classname, Vector3 origin, string weapon)
        {
            Function.Call(ScriptNames.FunctionList.spawnturret, classname, origin, weapon);
            return (Entity)Function.GetReturns();
        }

        public static Entity SpawnVehicle(string model, string targetname, string vehicleType, Vector3 origin, Vector3 angles, Entity owner)
        {
            Function.Call(ScriptNames.FunctionList.spawnvehicle, model, targetname, vehicleType, origin, angles, owner);
            return (Entity)Function.GetReturns();
        }

        public static void Spawn(this Entity entity, Vector3 origin, Vector3 angles)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.target_spawn, origin, angles);
        }

        public static Entity SpawnPlane(Entity owner, string classname, Vector3 origin, string friendlyIcon, string enemyIcon)
        {
            Function.Call(ScriptNames.FunctionList.spawnplane, owner, classname, origin, friendlyIcon, enemyIcon);
            return (Entity)Function.GetReturns();
        }

        public static Entity SpawnHelicopter(Entity owner, Vector3 pathStart, Vector3 forward, string vehicle, string model)
        {
            Function.Call(ScriptNames.FunctionList.spawnhelicopter, owner, pathStart, forward, vehicle, model);
            return (Entity)Function.GetReturns();
        }

        public static Entity CreateAttractorEnt(Entity entity, int strength, int range)
        {
            Function.Call(ScriptNames.FunctionList.createattractorent, entity, strength, range);
            return (Entity)Function.GetReturns();
        }

        public static Entity CreateAttractorOrigin(Vector3 origin, int strength, int range)
        {
            Function.Call(ScriptNames.FunctionList.createattractororigin, origin, strength, range);
            return (Entity)Function.GetReturns();
        }

        public static Entity CreateRepulsorEnt(Entity entity, int strength, int range)
        {
            Function.Call(ScriptNames.FunctionList.createrepulsorent, entity, strength, range);
            return (Entity)Function.GetReturns();
        }

        public static Entity CreateRepulsorOrigin(Vector3 origin, int strength, int range)
        {
            Function.Call(ScriptNames.FunctionList.createrepulsororigin, origin, strength, range);
            return (Entity)Function.GetReturns();
        }
    }
}
