namespace ScriptArrayTest
{
    using System;
    using System.Collections.Generic;
    using System.IO;
    using InfinityScript;

    /// <summary>
    /// Runtime smoke test for ScriptArray. Primary path: OnServerFrame (host
    /// invokes it every frame, no GSC glue needed); one-shot on frame 300.
    /// Writes results to scripts\scriptarray_test.log.
    /// </summary>
    public class ScriptArrayTest : BaseScript
    {
        private const string LogPath = @"C:\Games\Call of Duty - Modern Warfare 3\scripts\scriptarray_test.log";
        private const int RunAtFrame = 300;

        private int _frames;

        private static Entity _bot;

        public ScriptArrayTest()
        {
            // first bot (EntRef < 10) — probe target for the GSC-field read test
            PlayerConnected += player =>
            {
                if (_bot == null && player.EntRef >= 0 && player.EntRef < 10)
                {
                    _bot = player;
                }
            };

            File.AppendAllText(LogPath, "=== ctor " + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + " ===" + Environment.NewLine);
        }

        public override void OnStartGameType()
        {
            File.AppendAllText(LogPath, "=== OnStartGameType fired ===" + Environment.NewLine);
        }

        public override void OnServerFrame()
        {
            _frames++;
            if (_frames == 1)
            {
                File.AppendAllText(LogPath, "=== OnServerFrame alive ===" + Environment.NewLine);
            }

            if (_frames == RunAtFrame)
            {
                Run("T1", TestStrTok);
                Run("T2", TestKeys);
                Run("T3", TestAverage);
                Run("T4", TestBulletTrace);
                File.AppendAllText(LogPath, "=== done (frame " + _frames + ") ===" + Environment.NewLine);
            }

            // T5 runs later: the gametype sets bot script fields (sessionteam)
            // around spawn time, which is well past frame 300.
            if (_bot != null && (_frames == 600 || _frames == 1200))
            {
                Run("T5" + _frames, () => TestGscField(_bot));
            }
        }

        private static void Run(string name, Action test)
        {
            try
            {
                test();
            }
            catch (Exception ex)
            {
                Log(name + " FAILED: " + ex);
            }
        }

        private static void Log(string line)
        {
            File.AppendAllText(LogPath, line + Environment.NewLine);
        }

        private static void TestStrTok()
        {
            ScriptArray tokens = GSCFunctions.StrTok("alpha beta gamma", " ");
            Log("T1 Count=" + tokens.Count + " (expect 3)");
            Log("T1 values: " + tokens[0] + " | " + tokens[1] + " | " + tokens[2]);
            Log("T1 dump: " + tokens);
        }

        private static void TestKeys()
        {
            ScriptArray tokens = GSCFunctions.StrTok("alpha beta gamma", " ");
            ScriptArray keys = GSCFunctions.GetArrayKeys(tokens);
            Parameter first = GSCFunctions.GetFirstArrayKey(keys);
            Parameter next = GSCFunctions.GetNextArrayKey(keys, first);
            Log("T2 keys.Count=" + keys.Count + " (expect 3) first=" + first + " (expect 0) next=" + next + " (expect 1)");
        }

        private static void TestAverage()
        {
            ScriptArray points = ScriptArray.FromValues(new Vector3(1, 2, 3), new Vector3(3, 2, 1));
            Vector3 average = GSCFunctions.AveragePoint(points);
            Log("T3 average=" + average + " (expect (2, 2, 2))");

            ScriptArray normals = ScriptArray.FromValues(new Parameter(1f), new Parameter(3f));
            float averageNormal = GSCFunctions.AverageNormal(normals);
            Log("T3 averageNormal=" + averageNormal + " (expect 2)");
        }

        /// <summary>
        /// T5: reads a GSC script field the gametype sets on players at spawn
        /// (string-keyed entity field, stored as a child of the entity's VM
        /// variable — the same table ScriptArray walks).
        /// </summary>
        private static void TestGscField(Entity bot)
        {
            ScriptArray fields = ScriptArray.FromEntity(bot);
            if (fields == null)
            {
                Log("T5 entity has no VM variable");
                return;
            }

            Log("T5 varId=" + fields.VarId + " Count=" + fields.Count);
            Log("T5 dump: " + ScriptArray.DumpEntityFields(bot));

            var names = new List<string>();
            foreach (Parameter key in fields.Keys)
            {
                if (key != null && key.Type == VariableType.String)
                {
                    names.Add(key.As<string>() ?? string.Empty);
                }
            }

            for (int i = 0; i < names.Count; i += 40)
            {
                int n = Math.Min(40, names.Count - i);
                Log("T5 fields[" + i + "+" + n + "]=" + string.Join(",", names.GetRange(i, n)));
            }

            foreach (string probe in new[] { "score", "sessionteam", "assistedCapture", "KILLSTREAKS_ESCORT_AIRDROP" })
            {
                Parameter value = fields[probe];
                string asArray = null;
                if (value != null && value.Type == VariableType.Array)
                {
                    ScriptArray arr = value.As<ScriptArray>();
                    asArray = " -> ScriptArray Count=" + arr.Count + " [" + arr + "]";
                }

                Log("T5 probe " + probe + "=" + (value == null ? "<null>" : value.Type + ": " + value + asArray));
            }
        }

        private static void TestBulletTrace()
        {
            ScriptArray trace = GSCFunctions.BulletTrace(new Vector3(0, 0, 10000), new Vector3(0, 0, -10000), true, Entity.Level);
            Log("T4a diag=" + ScriptArray.LastStackDiagnostic);
            if (trace == null)
            {
                Log("T4a trace=null (engine returned nothing or entity)");
                return;
            }

            Log("T4a kind@wrap=" + trace.Kind + " VarId=" + trace.VarId + " raw: " + trace.DumpRaw());
            Run("T4b", delegate
            {
                Log("T4b kind=" + trace.Kind + " (expect 19 struct) Count=" + trace.Count);
                Log("T4b dump: " + trace);
                Parameter position = trace["position"];
                Log("T4b position=" + (position == null ? "<null>" : position.Type + " " + position));
            });
        }
    }
}
