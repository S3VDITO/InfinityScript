﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static void Objective_Add(int objectiveNumber, string state, Vector3? position = null, string shader = "")
        {
            if (!position.HasValue && shader == string.Empty)
            {
                Function.Call(ScriptNames.FunctionList.objective_add, objectiveNumber, state);
            }
            else if (shader == string.Empty)
            {
                Function.Call(ScriptNames.FunctionList.objective_add, objectiveNumber, state, position.HasValue ? (Parameter)position.GetValueOrDefault() : null);
            }
            else
            {
                Function.Call(ScriptNames.FunctionList.objective_add, objectiveNumber, state, position.HasValue ? (Parameter)position.GetValueOrDefault() : null, shader);
            }
        }

        public static void Objective_Current(int objectiveIndex, params int[] additionalIndex)
        {
            List<Parameter> parametersArray = new List<Parameter>() { objectiveIndex };
            parametersArray = parametersArray.Concat(additionalIndex.Select(x => new Parameter(x))).ToList();

            Function.Call(ScriptNames.FunctionList.objective_current, parametersArray.ToArray());
        }

        public static void Objective_Delete(int objectiveNumber)
        {
            Function.Call(ScriptNames.FunctionList.objective_delete, objectiveNumber);
        }

        public static void Objective_Icon(int objectiveNumber, string icon)
        {
            Function.Call(ScriptNames.FunctionList.objective_icon, objectiveNumber, icon);
        }

        public static void Objective_OnEntity(int objectiveNumber, Entity entity)
        {
            Function.Call(ScriptNames.FunctionList.objective_onentity, objectiveNumber, entity);
        }

        public static void Objective_Position(int objectiveNumber, Vector3 position)
        {
            Function.Call(ScriptNames.FunctionList.objective_position, objectiveNumber, position);
        }

        public static void Objective_State(int objectiveNumber, string state)
        {
            Function.Call(ScriptNames.FunctionList.objective_state, objectiveNumber, state);
        }

        public static void Objective_Team(int objectiveNumber, string team)
        {
            Function.Call(ScriptNames.FunctionList.objective_team, objectiveNumber, team);
        }

        public static void PingPlayer(this Entity player)
        {
            Function.SetEntRef(player.EntRef);
            Function.Call(ScriptNames.FunctionList.pingplayer);
        }

        public static void Objective_Player(int objectiveNumber, int playerNumber)
        {
            Function.Call(ScriptNames.FunctionList.objective_player, objectiveNumber, playerNumber);
        }

        public static void Objective_PlayerTeam(int objectiveNumber, int playerNumber)
        {
            Function.Call(ScriptNames.FunctionList.objective_playerteam, objectiveNumber, playerNumber);
        }

        public static void Objective_PlayerEnemyTeam(int objectiveNumber, int playerNumber)
        {
            Function.Call(ScriptNames.FunctionList.objective_playerenemyteam, objectiveNumber, playerNumber);
        }
    }
}
