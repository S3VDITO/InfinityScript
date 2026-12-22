﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Level state: match data, gametype, map and time queries.
    public static partial class GSCFunctions
    {
        public static void Earthquake(float scale, float duration, Vector3 source, int radius)
        {
            Function.Call(ScriptNames.FunctionList.earthquake, scale, duration, source, radius);
        }

        public static void ExitLevel(bool savePersistent)
        {
            Function.Call(ScriptNames.FunctionList.exitlevel, savePersistent);
        }

        public static float GetNorthYaw()
        {
            Function.Call(ScriptNames.FunctionList.getnorthyaw);
            return Function.GetReturnsAsFloat();
        }

        public static int GetStartTime()
        {
            Function.Call(ScriptNames.FunctionList.getstarttime);
            return Function.GetReturnsAsInt();
        }

        public static int GetTime()
        {
            Function.Call(ScriptNames.FunctionList.gettime);
            return Function.GetReturnsAsInt();
        }

        public static bool IsSplitScreen()
        {
            Function.Call(ScriptNames.FunctionList.issplitscreen);
            return Function.GetReturnsAsBool();
        }

        public static bool IsValidGametype(string gametype)
        {
            Function.Call(ScriptNames.FunctionList.isvalidgametype, gametype);
            return Function.GetReturnsAsBool();
        }

        public static bool MapExists(string mapname)
        {
            Function.Call(ScriptNames.FunctionList.mapexists, mapname);
            return Function.GetReturnsAsBool();
        }

        public static void SetClientNameMode(string mode)
        {
            Function.Call(ScriptNames.FunctionList.setclientnamemode, mode);
        }

        public static void SetGameEndTime(int time)
        {
            Function.Call(ScriptNames.FunctionList.setgameendtime, time);
        }

        public static void SetMapCenter(Vector3 center)
        {
            Function.Call(ScriptNames.FunctionList.setmapcenter, center);
        }

        public static void SetMiniMap(string material, int upperLeftX, int upperLeftY, int lowerRightX, int lowerRightY)
        {
            Function.Call(ScriptNames.FunctionList.setminimap, material, upperLeftX, upperLeftY, lowerRightX, lowerRightY);
        }

        public static void SetWinningPlayer(Entity player)
        {
            Function.Call(ScriptNames.FunctionList.setwinningplayer, player);
        }

        public static void SetWinningTeam(string team)
        {
            Function.Call(ScriptNames.FunctionList.setwinningteam, team);
        }

        public static void UpdateClientNames()
        {
            Function.Call(ScriptNames.FunctionList.updateclientnames);
        }

        public static int WorldEntNumber()
        {
            Function.Call(ScriptNames.FunctionList.worldentnumber);
            return Function.GetReturnsAsInt();
        }

        public static void SetSunlight(Vector3 rgb)
        {
            Function.Call(ScriptNames.FunctionList.setsunlight, rgb.X, rgb.Y, rgb.Z);
        }

        public static void ResetSunlight()
        {
            Function.Call(ScriptNames.FunctionList.resetsunlight);
        }

        public static void Map_Restart()
        {
            Function.Call(ScriptNames.FunctionList.map_restart);
        }

        public static void MatchEnd()
        {
            Function.Call(ScriptNames.FunctionList.matchend);
        }

        public static void EndParty()
        {
            Function.Call(ScriptNames.FunctionList.endparty);
        }

        public static int GetUAVStrengthMin()
        {
            Function.Call(ScriptNames.FunctionList.getuavstrengthmin);
            return Function.GetReturnsAsInt();
        }

        public static int GetUAVStrengthMax()
        {
            Function.Call(ScriptNames.FunctionList.getuavstrengthmax);
            return Function.GetReturnsAsInt();
        }

        public static int GetUAVStrengthLevelNeutral()
        {
            Function.Call(ScriptNames.FunctionList.getuavstrengthlevelneutral);
            return Function.GetReturnsAsInt();
        }

        public static int GetUAVStrengthLevelShowEnemyFastSweep()
        {
            Function.Call(ScriptNames.FunctionList.getuavstrengthlevelshowenemyfastsweep);
            return Function.GetReturnsAsInt();
        }

        public static int GetUAVStrengthLevelShowEnemyDirectional()
        {
            Function.Call(ScriptNames.FunctionList.getuavstrengthlevelshowenemydirectional);
            return Function.GetReturnsAsInt();
        }

        public static void SetMatchData(params Parameter[] data)
        {
            Function.Call(ScriptNames.FunctionList.setmatchdata, data);
        }

        public static Parameter GetMatchData(params Parameter[] data)
        {
            Function.Call(ScriptNames.FunctionList.getmatchdata, data);
            return new Parameter(Function.GetReturns());
        }

        public static void SendMatchData()
        {
            Function.Call(ScriptNames.FunctionList.sendmatchdata);
        }

        public static void ClearMatchData()
        {
            Function.Call(ScriptNames.FunctionList.clearmatchdata);
        }

        public static void SetMatchDataDef(string name)
        {
            Function.Call(ScriptNames.FunctionList.setmatchdatadef, name);
        }

        public static void SetMatchClientIP(Entity client, int clientID)
        {
            Function.Call(ScriptNames.FunctionList.setmatchclientip, client, clientID);
        }

        public static void SetMatchDataID()
        {
            Function.Call(ScriptNames.FunctionList.setmatchdataid);
        }

        public static void SetClientMatchData(params Parameter[] data)
        {
            Function.Call(ScriptNames.FunctionList.setclientmatchdata, data);
        }

        public static Parameter GetClientMatchData(params Parameter[] dataNames)
        {
            Function.Call(ScriptNames.FunctionList.getclientmatchdata, dataNames);
            return new Parameter(Function.GetReturns());
        }

        public static void SetClientMatchDataDef(string name)
        {
            Function.Call(ScriptNames.FunctionList.setclientmatchdatadef, name);
        }

        public static void SendClientMatchData()
        {
            Function.Call(ScriptNames.FunctionList.sendclientmatchdata);
        }

        public static string GetMatchRulesData(string rule, params string[] parameters)
        {
            List<Parameter> parametersArray = new List<Parameter>()
            {
                rule,
            };
            parametersArray = parametersArray.Concat(parameters.Select(x => new Parameter(x))).ToList();
            Function.Call(ScriptNames.FunctionList.getmatchrulesdata, parametersArray.ToArray());
            return Function.GetReturnsAsString();
        }

        public static bool IsUsingMatchRulesData()
        {
            Function.Call(ScriptNames.FunctionList.isusingmatchrulesdata);
            return Function.GetReturnsAsBool();
        }

        public static void EndLobby()
        {
            Function.Call(ScriptNames.FunctionList.endlobby);
        }

        public static string GetMapCustom(string name)
        {
            Function.Call(ScriptNames.FunctionList.getmapcustom, name);
            return Function.GetReturnsAsString();
        }

        public static void UpdateSkill(Entity attacker, Entity defender, string gametype, float scalar)
        {
            Function.Call(ScriptNames.FunctionList.updateskill, attacker, defender, gametype, scalar);
        }

        public static void SetNorthYaw(int yaw)
        {
            Function.Call(ScriptNames.FunctionList.setnorthyaw, yaw);
        }

        public static void SetSlowMotion(float startScale, float endScale, float lerpDuration)
        {
            Function.Call(ScriptNames.FunctionList.setslowmotion, startScale, endScale, lerpDuration);
        }

        public static void SetExpFog(float startDist, float halfwayDist, Vector3 rgb, float opacity, float transitionTime, Vector3 sunRGB, float sunOpacity, Vector3 sunDirection, float sunBeginFadeAngle, float sunEndFadeAngle)
        {
            Function.Call(ScriptNames.FunctionList.setexpfog, startDist, halfwayDist, rgb.X, rgb.Y, rgb.Z, opacity, transitionTime, sunRGB.X, sunRGB.Y, sunRGB.Z, sunOpacity, sunDirection, sunBeginFadeAngle, sunEndFadeAngle);
        }

        public static Entity GetVehicleNode(string name, string key)
        {
            Function.Call(ScriptNames.FunctionList.getvehiclenode, name, key);
            return Function.GetReturnsAsEntity();
        }

        public static ScriptArray GetVehicleNodeArray(string name, string key)
        {
            Function.Call(ScriptNames.FunctionList.getvehiclenodearray, name, key);
            return Function.GetReturnsAsScriptArray();
        }

        public static ScriptArray GetAllVehicleNodes()
        {
            Function.Call(ScriptNames.FunctionList.getallvehiclenodes);
            return Function.GetReturnsAsScriptArray();
        }

        public static int GetNumVehicles()
        {
            Function.Call(ScriptNames.FunctionList.getnumvehicles);
            return Function.GetReturnsAsInt();
        }

        public static ScriptArray Vehicle_GetSpawnerArray()
        {
            Function.Call(ScriptNames.FunctionList.vehicle_getspawnerarray);
            return Function.GetReturnsAsScriptArray();
        }

        public static ScriptArray Vehicle_GetArray()
        {
            Function.Call(ScriptNames.FunctionList.vehicle_getarray);
            return Function.GetReturnsAsScriptArray();
        }

        public static int GetCounterTotal(string stat)
        {
            Function.Call(ScriptNames.FunctionList.getcountertotal, stat);
            return Function.GetReturnsAsInt();
        }

        public static void IncrementCounter(string stat, int increment)
        {
            Function.Call(ScriptNames.FunctionList.incrementcounter, stat, increment);
        }
    }
}
