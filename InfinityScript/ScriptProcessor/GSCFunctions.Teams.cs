﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Team state queries.
    public static partial class GSCFunctions
    {
        public static int GetAssignedTeam(Entity player)
        {
            Function.Call(ScriptNames.FunctionList.getassignedteam, player);
            return Function.GetReturnsAsInt();
        }

        public static int GetTeamPlayersAlive(string team)
        {
            Function.Call(ScriptNames.FunctionList.getteamplayersalive, team);
            return Function.GetReturnsAsInt();
        }

        public static bool GetTeamRadar(string team)
        {
            Function.Call(ScriptNames.FunctionList.getteamradar, team);
            return Function.GetReturnsAsBool();
        }

        public static int GetTeamScore(string team)
        {
            Function.Call(ScriptNames.FunctionList.getteamscore, team);
            return Function.GetReturnsAsInt();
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
            return Function.GetReturnsAsInt();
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
            return Function.GetReturnsAsBool();
        }
    }
}
