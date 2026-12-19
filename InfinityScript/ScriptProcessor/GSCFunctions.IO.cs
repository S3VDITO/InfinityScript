﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // GSC file I/O.
    public static partial class GSCFunctions
    {
        public static int CloseFile(int fileNum)
        {
            Function.Call(ScriptNames.FunctionList.closefile, fileNum);
            return Function.GetReturnsAsInt();
        }

        public static void FGetArg(int fileNum, int arg)
        {
            Function.Call(ScriptNames.FunctionList.fgetarg, fileNum, arg);
        }

        public static void FPrintFields(int fileNum, params Parameter[] output)
        {
            throw new NotImplementedException();
        }

        public static void FPrintLn(int fileNum, string output)
        {
            Function.Call(ScriptNames.FunctionList.fprintln, fileNum, output);
        }

        public static int FReadLn(int fileNum)
        {
            Function.Call(ScriptNames.FunctionList.freadln, fileNum);
            return Function.GetReturnsAsInt();
        }

        public static int OpenFile(string filename, string mode)
        {
            Function.Call(ScriptNames.FunctionList.openfile, filename, mode);
            return Function.GetReturnsAsInt();
        }
    }
}
