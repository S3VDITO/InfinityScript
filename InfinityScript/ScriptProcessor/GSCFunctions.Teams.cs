﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static int GetAssignedTeam(Entity player)
        {
            Function.Call(ScriptNames.FunctionList.getassignedteam, player);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static int GetTeamPlayersAlive(string team)
        {
            Function.Call(ScriptNames.FunctionList.getteamplayersalive, team);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static bool GetTeamRadar(string team)
        {
            Function.Call(ScriptNames.FunctionList.getteamradar, team);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static int GetTeamScore(string team)
        {
            Function.Call(ScriptNames.FunctionList.getteamscore, team);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static void SetTeamRadar(string team, bool availability)
        {
            Function.Call(ScriptNames.FunctionList.setteamradar, team, availability);
        }

        public static void SetTeamScore(string team, int score)
        {
            Function.Call(ScriptNames.FunctionList.setteamscore, team, score);
        }

        public static void SetPlayerTeamRank(Entity player, int clientID, int rank)
        {
            Function.Call(ScriptNames.FunctionList.setplayerteamrank, player, clientID, rank);
        }

        public static void SetTeamRadarStrength(string team, int strength)
        {
            Function.Call(ScriptNames.FunctionList.setteamradarstrength, team, strength);
        }

        public static int GetTeamRadarStrength(string team)
        {
            Function.Call(ScriptNames.FunctionList.getteamradarstrength, team);
            return Convert.ToInt32(Function.GetReturns());
        }

        public static void BlockTeamRadar(string team)
        {
            Function.Call(ScriptNames.FunctionList.blockteamradar, team);
        }

        public static void UnBlockTeamRadar(string team)
        {
            Function.Call(ScriptNames.FunctionList.unblockteamradar, team);
        }

        public static bool IsTeamRadarBlocked(string team)
        {
            Function.Call(ScriptNames.FunctionList.isteamradarblocked, team);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }
    }
}
