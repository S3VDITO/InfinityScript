﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // String helpers and script log calls.
    public static partial class GSCFunctions
    {
        public static string GetSubStr(string text, int startIndex, int endIndex = -1)
        {
            Function.Call(ScriptNames.FunctionList.getsubstr, text, startIndex, endIndex);
            return Function.GetReturnsAsString();
        }

        public static bool IsSubStr(string text, string subString)
        {
            Function.Call(ScriptNames.FunctionList.issubstr, text, subString);
            return Function.GetReturnsAsBool();
        }

        /// <summary>Splits <paramref name="text"/> by any character of <paramref name="delim"/> into a managed array (empty tokens are dropped).</summary>
        public static ScriptArray StrTok(string text, string delim)
        {
            var values = new List<Parameter>();
            if (!string.IsNullOrEmpty(text))
            {
                char[] delimiters = string.IsNullOrEmpty(delim) ? null : delim.ToCharArray();
                foreach (string token in text.Split(delimiters))
                {
                    if (token.Length > 0)
                    {
                        values.Add(new Parameter(token));
                    }
                }
            }

            return ScriptArray.CreateManaged(values);
        }

        public static string ToLower(string text)
        {
            Function.Call(ScriptNames.FunctionList.tolower, text);
            return Function.GetReturnsAsString();
        }

        public static bool IsEndStr(string text, string endString)
        {
            Function.Call(ScriptNames.FunctionList.isendstr, text, endString);
            return Function.GetReturnsAsBool();
        }

        public static bool StriCmp(string str1, string str2)
        {
            Function.Call(ScriptNames.FunctionList.stricmp, str1, str2);
            return Function.GetReturnsAsBool();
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
