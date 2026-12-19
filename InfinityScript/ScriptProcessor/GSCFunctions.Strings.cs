﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public static partial class GSCFunctions
    {
        public static string GetSubStr(string text, int startIndex, int endIndex = -1)
        {
            Function.Call(ScriptNames.FunctionList.getsubstr, text, startIndex, endIndex);
            return (string)Function.GetReturns();
        }

        public static bool IsSubStr(string text, string subString)
        {
            Function.Call(ScriptNames.FunctionList.issubstr, text, subString);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static Array StrTok(string text, string delim)
        {
            throw new NotImplementedException();
        }

        public static string ToLower(string text)
        {
            Function.Call(ScriptNames.FunctionList.tolower, text);
            return (string)Function.GetReturns();
        }

        public static bool IsEndStr(string text, string endString)
        {
            Function.Call(ScriptNames.FunctionList.isendstr, text, endString);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static bool StriCmp(string str1, string str2)
        {
            Function.Call(ScriptNames.FunctionList.stricmp, str1, str2);
            return (uint)Convert.ToInt32(Function.GetReturns()) > 0U;
        }

        public static void LogPrint(string text)
        {
            Function.Call(ScriptNames.FunctionList.logprint, text);
        }

        public static void LogString(string text)
        {
            Function.Call(ScriptNames.FunctionList.logstring_0, text);
        }

        public static void ResetTimeout()
        {
            Function.Call(ScriptNames.FunctionList.resettimeout);
        }

        public static void SetArchive()
        {
            Function.Call(ScriptNames.FunctionList.setarchive);
        }
    }
}
