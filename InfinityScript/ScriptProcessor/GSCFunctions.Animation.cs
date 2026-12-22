﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Animation and model helpers.
    public static partial class GSCFunctions
    {
        public static bool AnimHasNoteTrack(string animation, string noteTrackName)
        {
            Function.Call(ScriptNames.FunctionList.animhasnotetrack, animation, noteTrackName);
            return Function.GetReturnsAsBool();
        }

        public static float GetAngleDelta(string animation, float startTime = 0.0f, float endTime = 1f)
        {
            Function.Call(ScriptNames.FunctionList.getangledelta, animation, startTime, endTime);
            return Function.GetReturnsAsFloat();
        }

        public static float GetAnimLength(string primitiveAnimation)
        {
            Function.Call(ScriptNames.FunctionList.getanimlength, primitiveAnimation);
            return Function.GetReturnsAsFloat();
        }

        public static float GetMoveDelta(string animation, float startTime = 0.0f, float endTime = 1f)
        {
            Function.Call(ScriptNames.FunctionList.getmovedelta, animation, startTime, endTime);
            return Function.GetReturnsAsFloat();
        }

        public static ScriptArray GetNoteTrackTimes(string animation, string noteTrackName)
        {
            Function.Call(ScriptNames.FunctionList.getnotetracktimes, animation, noteTrackName);
            return Function.GetReturnsAsScriptArray();
        }

        public static int GetNumParts(string model)
        {
            Function.Call(ScriptNames.FunctionList.getnumparts, model);
            return Function.GetReturnsAsInt();
        }

        public static string GetPartName(string model, int index)
        {
            Function.Call(ScriptNames.FunctionList.getpartname, model, index);
            return Function.GetReturnsAsString();
        }

        public static Vector3 GetTagAngles(this Entity entity, string tagName)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.gettagangles, tagName);
            return Function.GetReturnsAsVector3();
        }

        public static Vector3 GetTagOrigin(this Entity entity, string tagName)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.gettagorigin, tagName);
            return Function.GetReturnsAsVector3();
        }

        public static void ScriptModelPlayAnim(this Entity entity, string animation)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.scriptmodelplayanim, animation);
        }

        public static void ScriptModelClearAnim(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.scriptmodelclearanim);
        }

        public static string GetCorpseAnim(this Entity entity)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.getcorpseanim);
            return Function.GetReturnsAsString();
        }
    }
}
