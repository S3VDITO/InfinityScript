﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // Test clients and assertion helpers.
    public static partial class GSCFunctions
    {
        public static Entity AddTestClient()
        {
            Function.Call(ScriptNames.FunctionList.addtestclient);
            return Function.GetReturnsAsEntity();
        }

        public static void Assert(bool value)
        {
            Function.Call(ScriptNames.FunctionList.assert, value);
        }

        public static void AssertEx(bool value, string message)
        {
            Function.Call(ScriptNames.FunctionList.assertex, value, message);
        }

        public static void AssertMsg(string message)
        {
            Function.Call(ScriptNames.FunctionList.assertmsg, message);
        }
    }
}
