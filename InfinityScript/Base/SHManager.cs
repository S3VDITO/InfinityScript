namespace InfinityScript
{
    using System;

    /// <summary>
    /// The engine-facing event pump. The native host calls into these static
    /// handlers for every server event; they translate raw engine stacks into
    /// typed .NET calls and fan them out to every loaded <see cref="BaseScript"/>.
    /// </summary>
    internal static class SHManager
    {
        /// <summary>Notify type the engine fires for touch events; it carries no useful data and is dropped.</summary>
        private const string TouchNotify = "touch";

        /// <summary>Team id the engine uses for "all teams" chat.</summary>
        private const int AllTeamsId = 0;

        public static void Initialize()
        {
            Log.Initialize(LogLevel.All);
            Log.AddListener(new FileLogListener("InfinityScript.log", false));
            Log.AddListener(new TraceLogListener());
            Log.AddListener(new GameLogListener());

            try
            {
                ScriptLoader.Initialize();
            }
            catch (Exception ex)
            {
                // A broken script environment is unrecoverable for the server.
                Log.Critical(ex.ToString());
                Environment.Exit(0);
            }
        }

        public static void RunFrame()
        {
            try
            {
                ScriptProcessor.RunAll(script => script.RunFrame());

                // Timers and notifies are global and must be processed once per frame,
                // not once per loaded script.
                Notifiable.ProcessTimers();
                Notifiable.ProcessNotifications();
            }
            catch (Exception ex)
            {
                Log.Critical(ex.ToString());
                Environment.Exit(0);
            }
        }

        public static void Shutdown()
        {
            ScriptProcessor.RunAll(script => script.OnExitLevel());

            // map boundary: scripts reload for the next map and re-register
            // their timers/waiters — stale ones would fire into dead scripts.
            Notifiable.Reset();
        }

        public static void LoadScript(string scriptName) =>
            ScriptLoader.LoadAssemblies("scripts", scriptName);

        public static bool HandleSay(int clientNum, string clientName, ref string message, int team)
        {
            Entity entity = Entity.GetEntity(clientNum);
            bool eatgame = false;
            bool eatscript = false;
            string messageTemp = message;

            // Every script sees the (possibly rewritten) message; a script
            // returning EatScript stops the OnSay cascade for all following
            // scripts, EatGame additionally tells the engine to swallow it.
            ScriptProcessor.RunAll(script =>
            {
                if (eatscript)
                {
                    return;
                }

                EventEat handled = script.OnSay3(entity, team == AllTeamsId ? ChatType.All : ChatType.Team, clientName, ref messageTemp);

                eatgame = eatgame || handled.HasFlag(EventEat.EatGame);
                eatscript = handled.HasFlag(EventEat.EatScript);

                if (eatscript)
                {
                    return;
                }

                handled = script.OnSay2(entity, clientName, messageTemp);
                eatgame = eatgame || handled.HasFlag(EventEat.EatGame);
                eatscript = handled.HasFlag(EventEat.EatScript);

                if (eatscript)
                {
                    return;
                }

                script.OnSay(entity, clientName, messageTemp);
            });

            message = messageTemp;

            return eatgame;
        }

        public static void HandleCall(int entityRef, CallType funcID)
        {
            Entity entity = Entity.GetEntity(entityRef);
            Parameter[] paras = CollectParameters(GameInterface.Notify_NumArgs());

            switch (funcID)
            {
                case CallType.LastStand:
                {
                    var inflictor = paras[0].As<Entity>();
                    var attacker = paras[1].As<Entity>();
                    int damage = paras[2].As<int>();
                    var mod = paras[3].As<string>();
                    var weapon = paras[4].As<string>();
                    var dir = paras[5].As<Vector3>();
                    var hitLoc = paras[6].As<string>();
                    int timeOffset = paras[7].As<int>();
                    int deathAnimDuration = paras[8].As<int>();

                    ScriptProcessor.RunAll(script => script.OnPlayerLastStand(entity, inflictor, attacker, damage, mod, weapon, dir, hitLoc, timeOffset, deathAnimDuration));
                    break;
                }

                case CallType.StartGameType:
                    ScriptProcessor.RunAll(script => script.OnStartGameType());
                    break;

                case CallType.PlayerConnect:
                {
                    // The slot may have been used by a previous player: drop their script fields.
                    entity.ClearAllFields();

                    if (!BaseScript.Players.Contains(entity))
                    {
                        BaseScript.Players.Add(entity);
                    }

                    ScriptProcessor.RunAll(script => script.OnPlayerConnecting(entity));
                    break;
                }

                case CallType.PlayerDisconnect:
                {
                    ScriptProcessor.RunAll(script => script.OnPlayerDisconnect(entity));
                    BaseScript.Players.Remove(entity);
                    break;
                }

                case CallType.PlayerDamage:
                {
                    var inflictor = paras[0].As<Entity>();
                    var attacker = paras[1].As<Entity>();
                    int damage = paras[2].As<int>();
                    int dFlags = paras[3].As<int>();
                    var mod = paras[4].As<string>();
                    var weapon = paras[5].As<string>();
                    var point = ZeroIfNull(paras[6]);
                    var dir = ZeroIfNull(paras[7]);
                    var hitLoc = paras[8].As<string>();

                    ScriptProcessor.RunAll(script => script.OnPlayerDamage(entity, inflictor, attacker, damage, dFlags, mod, weapon, point, dir, hitLoc));
                    break;
                }

                case CallType.PlayerKilled:
                {
                    var inflictor = paras[0].As<Entity>();
                    var attacker = paras[1].As<Entity>();
                    int damage = paras[2].As<int>();
                    var mod = paras[3].As<string>();
                    var weapon = paras[4].As<string>();
                    var dir = ZeroIfNull(paras[5]);
                    var hitLoc = paras[6].As<string>();

                    ScriptProcessor.RunAll(script => script.OnPlayerKilled(entity, inflictor, attacker, damage, mod, weapon, dir, hitLoc));
                    break;
                }

                case CallType.VehicleDamage:
                {
                    var inflictor = paras[0].As<Entity>();
                    var attacker = paras[1].As<Entity>();
                    int damage = paras[2].As<int>();
                    int dFlags = paras[3].As<int>();
                    var mod = paras[4].As<string>();
                    var weapon = paras[5].As<string>();
                    var point = paras[6].As<Vector3>();
                    var dir = paras[7].As<Vector3>();
                    var hitLoc = paras[8].As<string>();
                    int timeOffset = paras[9].As<int>();
                    int modelIndex = paras[10].As<int>();
                    var partName = paras[11].As<string>();

                    ScriptProcessor.RunAll(script => script.OnVehicleDamage(entity, inflictor, attacker, damage, dFlags, mod, weapon, point, dir, hitLoc, timeOffset, modelIndex, partName));
                    break;
                }

                case CallType.EndGame:
                    ScriptProcessor.RunAll(script => script.OnExitLevel());
                    break;
            }
        }

        public static void HandleNotify(int entity)
        {
            string type = GameInterface.Notify_Type();
            int numArgs = GameInterface.Notify_NumArgs();
            Parameter[] paras = CollectParameters(numArgs);

            if (type == TouchNotify)
            {
                return;
            }

            // Queued once globally; dispatched to Notifiable.Notified subscribers in RunFrame.
            Notifiable.QueueNotify(GameInterface.Script_ToEntRef(entity), type, paras);
        }

        public static bool HandleServerCommand(string commandName)
        {
            string[] args = new string[GameInterface.Cmd_Argc()];

            for (int i = 0; i < args.Length; i++)
            {
                args[i] = GameInterface.Cmd_Argv(i);
            }

            bool eat = false;

            ScriptProcessor.RunAll(script =>
            {
                eat |= script.OnServerCommand(commandName.ToLowerInvariant(), args);
            });

            return eat;
        }

        public static bool HandleClientCommand(string commandName, int entity)
        {
            string[] args = new string[GameInterface.Cmd_Argc_sv()];

            for (int i = 0; i < args.Length; i++)
            {
                args[i] = GameInterface.Cmd_Argv_sv(i);
            }

            Entity entObj = Entity.GetEntity(entity);
            bool handled = false;

            ScriptProcessor.RunAll(script =>
            {
                handled |= script.OnClientCommand(entObj, commandName.ToLowerInvariant(), args);
            });

            return handled;
        }

        public static bool HandleClientConnect(string connectString)
        {
            bool eat = false;

            try
            {
                // FRAGILE: splitting on the raw key names breaks if a player's
                // name itself contains one of them. Kept for compatibility
                // with the original InfinityScript connect-string format.
                string playerName = connectString.Split(new[] { "name" }, StringSplitOptions.None)[1];
                string playerHWID = connectString.Split(new[] { "HWID" }, StringSplitOptions.None)[1];
                string playerXUID = connectString.Split(new[] { "XUID" }, StringSplitOptions.None)[1];
                string playerIP = connectString.Split(new[] { "IP-string" }, StringSplitOptions.None)[1];
                string playerSID = connectString.Split(new[] { "steamid" }, StringSplitOptions.None)[1];
                string playerXNA = connectString.Split(new[] { "xnaddr" }, StringSplitOptions.None)[1];

                ScriptProcessor.RunAll(script =>
                {
                    string error = script.OnPlayerRequestConnection(playerName, playerHWID, playerXUID, playerIP, playerSID, playerXNA);

                    if (string.IsNullOrEmpty(error))
                    {
                        return;
                    }

                    eat = true;

                    GameInterface.SetConnectErrorMsg(error);
                });

                return eat;
            }
            catch (Exception ex)
            {
                Log.Error($"An error occurred during the handling of a client connecting: {ex}");

                return false;
            }
        }

        /// <summary>Reads the pending event's arguments off the engine stack.</summary>
        private static Parameter[] CollectParameters(int numArgs)
        {
            var paras = new Parameter[numArgs];

            for (int i = 0; i < numArgs; i++)
            {
                VariableType type = GameInterface.Script_GetType(i);
                paras[i] = new Parameter(type, Function.ReadStackValue(i, type));
            }

            return paras;
        }

        /// <summary>Engine damage events deliver a null position for world damage; scripts expect a zero vector.</summary>
        private static Vector3 ZeroIfNull(Parameter parameter) =>
            parameter.IsNull ? new Vector3(0.0f, 0.0f, 0.0f) : parameter.As<Vector3>();
    }
}
