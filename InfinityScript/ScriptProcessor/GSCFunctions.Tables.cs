﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // String table lookups.
    public static partial class GSCFunctions
    {
        public static string TableLookupIString(string filename, int column, Parameter value, int columnReturn)
        {
            Function.Call(ScriptNames.FunctionList.tablelookupistring, filename, column, value, columnReturn);
            return Function.GetReturnsAsString();
        }

        public static string TableLookup(string filename, int column, Parameter value, int columnReturn)
        {
            Function.Call(ScriptNames.FunctionList.tablelookup, filename, column, value, columnReturn);
            return Function.GetReturnsAsString();
        }

        public static void PreCacheFXTeamThermal(int effect, string tag)
        {
            Function.Call(ScriptNames.FunctionList.precachefxteamthermal, effect, tag);
        }

        public static void PreCacheMiniMapIcon(string icon)
        {
            Function.Call(ScriptNames.FunctionList.precacheminimapicon, icon);
        }

        public static void PreCacheMpAnim(string anim)
        {
            Function.Call(ScriptNames.FunctionList.precachempanim, anim);
        }

        public static void PreCacheLeaderboards(string leaderboard)
        {
            Function.Call(ScriptNames.FunctionList.precacheleaderboards, leaderboard);
        }

        public static string TableLookupByRow(string filename, int row, int column)
        {
            Function.Call(ScriptNames.FunctionList.tablelookupbyrow, filename, row, column);
            return Function.GetReturnsAsString();
        }

        public static string TableLookupIStringByRow(string filename, int row, int column)
        {
            Function.Call(ScriptNames.FunctionList.tablelookupistringbyrow, filename, row, column);
            return Function.GetReturnsAsString();
        }

        public static int TableLookupRowNum(string filename, int column, Parameter value)
        {
            Function.Call(ScriptNames.FunctionList.tablelookuprownum, filename, column, value);
            return Function.GetReturnsAsInt();
        }

        public static void PreCacheTurret(string weapon)
        {
            Function.Call(ScriptNames.FunctionList.precacheturret, weapon);
        }
    }
}
