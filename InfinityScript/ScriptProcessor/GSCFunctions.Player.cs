﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static void AllClientsPrint(string message)
        {
            Function.Call(ScriptNames.FunctionList.allclientsprint, message);
        }

        public static void AllowSpectateTeam(this Entity player, string team, bool canSpectate)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.allowspectateteam, team, canSpectate);
        }

        public static void Announcement(string message)
        {
            Function.Call(ScriptNames.FunctionList.announcement, message);
        }

        public static void BeginLocationSelection(this Entity player, string locationSelector)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.beginlocationselection, locationSelector);
        }

        public static void BeginLocationSelection(this Entity player, string locationSelector, float selectorSize)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.beginlocationselection, locationSelector, selectorSize);
        }

        public static void ClientAnnouncement(this Entity player, string message)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.clientannouncement, player, message);
        }

        public static void ClientPrint(this Entity player, string message)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.clientprint, player, message);
        }

        public static Entity ClonePlayer(this Entity player, int duration = -1)
        {
            Function.SetEntRef(player.EntRef);
            if (duration != -1)
            {
                Function.Call(ScriptNames.FunctionList.cloneplayer, duration);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.cloneplayer);
            }

            return (Entity)Function.GetReturns();
        }

        public static void DisableWeapons(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.disableweapons);
        }

        public static Entity DropItem(this Entity player, string itemName)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.dropitem, itemName);
            return (Entity)Function.GetReturns();
        }

        public static void EnableWeapons(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.enableweapons);
        }

        public static void EndLocationSelection(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.endlocationselection);
        }

        public static string GetViewmodel(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.getviewmodel);
            return (string)Function.GetReturns();
        }

        public static bool IsMantling(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.ismantling);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsOnLadder(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.isonladder);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsPlayerNumber(this Entity entity, int number)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.isplayernumber, entity, number);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsRagdoll(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.isragdoll);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool IsTalking(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.istalking);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void Kick(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.kick, player);
        }

        public static void MakeDvarServerInfo(string dvar, Parameter value)
        {
            Function.Call(ScriptNames.FunctionList.makedvarserverinfo, dvar, value);
        }

        public static void SayAll(this Entity player, string message)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.sayall, message);
        }

        public static void SayTeam(this Entity player, string message)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.sayteam, message);
        }

        public static void SetRank(this Entity player, int rank, int? prestige = null)
        {
            Function.SetEntRef(player.EntRef);
            if (prestige.HasValue)
            {
                int? nullable = prestige;
                Function.Call(ScriptNames.FunctionList.setrank, rank, nullable.HasValue ? (Parameter)nullable.GetValueOrDefault() : null);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.setrank, rank);
            }
        }

        public static void SetSpawnWeapon(this Entity player, string weapon)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.setspawnweapon, weapon);
        }

        public static void SetTeamForTrigger(Entity trigger, string team)
        {
            Function.SetEntRef(trigger.EntRef);
            Function.Call(ScriptNames.FunctionList.setteamfortrigger, team);
        }

        public static void ShowScoreBoard(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.showscoreboard);
        }

        public static void StartRagdoll(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.startragdoll);
        }

        public static void Suicide(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.suicide);
        }

        public static void UpdateDMScores(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.updatedmscores);
        }

        public static void UpdateScores(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.updatescores);
        }
    }
}
