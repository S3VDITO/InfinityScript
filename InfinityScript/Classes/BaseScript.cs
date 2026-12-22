namespace InfinityScript
{
    using System;
    using System.Collections;
    using System.Collections.Generic;

    using static InfinityScript.ThreadScript;

    /// <summary>
    /// Base class for every player script: subclass it, and the engine event
    /// pump (<see cref="SHManager"/>) calls the <c>On*</c> hooks on your
    /// instance. The parameterless public constructor is a load contract —
    /// <see cref="ScriptLoader"/> instantiates scripts through it.
    /// <para>
    /// Timer units: <see cref="OnInterval"/> and <see cref="AfterDelay"/> take
    /// <b>milliseconds</b> (one server frame is 50 ms at 20 tick/s).
    /// </para>
    /// </summary>
    public abstract class BaseScript : Notifiable
    {
        public BaseScript()
        {
            Thread(PlayerEventCoroutine("connecting", player => PlayerConnecting?.Invoke(player)));
            Thread(PlayerEventCoroutine("connected", player => PlayerConnected?.Invoke(player)));
        }

        /// <summary>Event raised for each player starting to connect (wire up via subclass constructors).</summary>
        protected event Action<Entity> PlayerConnecting;

        /// <summary>Event raised for each fully connected player.</summary>
        protected event Action<Entity> PlayerConnected;

        /// <summary>Event raised for each disconnecting player.</summary>
        protected event Action<Entity> PlayerDisconnected;

        /// <summary>
        /// All players currently connected, shared by every loaded script and
        /// maintained by the engine event pump (connect/disconnect events).
        /// </summary>
        public static List<Entity> Players { get; } = new List<Entity>();

        /// <summary>Legacy alias for <see cref="GSCFunctions.AllClientsPrint"/>.</summary>
        public static void AllClientPrint(string message) => GSCFunctions.AllClientsPrint(message);

        /// <summary>
        /// Registers a callback invoked every <paramref name="interval"/>
        /// milliseconds until it returns false.
        /// </summary>
        public static void OnInterval(int interval, Func<bool> function)
        {
            AddTimer(new ScriptTimer()
            {
                Func = function,
                TriggerTime = 0,
                Interval = interval,
            });
        }

        /// <summary>Runs <paramref name="function"/> once, <paramref name="delay"/> milliseconds from now.</summary>
        public static void AfterDelay(int delay, Action function)
        {
            AddTimer(new ScriptTimer()
            {
                Func = () =>
                {
                    function();
                    return false;
                },
                TriggerTime = GSCFunctions.GetTime() + delay,
                Interval = ScriptTimer.OneShotInterval,
            });
        }

        /// <summary>
        /// Fires a notify on the level entity, visible to every GSC listener
        /// waiting on it.
        /// </summary>
        public static void Notify(string notify, params Parameter[] parameters)
        {
            int pushed = Parameter.PushReversed(parameters);
            GameInterface.Script_NotifyLevel(notify, pushed);
        }

        /// <summary>Called when the gametype starts.</summary>
        public virtual void OnStartGameType()
        {
        }

        /// <summary>
        /// Gate for incoming client connections. Return a non-empty error
        /// message to reject the connection — the client is shown that
        /// message; return null or empty to accept.
        /// </summary>
        public virtual string OnPlayerRequestConnection(string playerName, string playerHWID, string playerXUID, string playerIP, string playerSteamID, string playerXNAddress) =>
            null;

        /// <summary>Called when a player starts connecting (before <see cref="OnPlayerConnected"/> hooks fire).</summary>
        public virtual void OnPlayerConnecting(Entity player)
        {
        }

        /// <summary>Called when a player leaves; the player is removed from <see cref="Players"/> afterwards.</summary>
        public virtual void OnPlayerDisconnect(Entity player)
        {
            PlayerDisconnected?.Invoke(player);
        }

        /// <summary>Called when a player takes damage. Point and direction are zero vectors for world damage.</summary>
        public virtual void OnPlayerDamage(Entity player, Entity inflictor, Entity attacker, int damage, int dFlags, string mod, string weapon, Vector3 point, Vector3 dir, string hitLoc)
        {
        }

        /// <summary>Called when a player dies.</summary>
        public virtual void OnPlayerKilled(Entity player, Entity inflictor, Entity attacker, int damage, string mod, string weapon, Vector3 dir, string hitLoc)
        {
        }

        /// <summary>Called once per server frame, before timers and notifies are processed.</summary>
        public virtual void OnServerFrame()
        {
        }

        /// <summary>Called when a vehicle takes damage.</summary>
        public virtual void OnVehicleDamage(Entity player, Entity inflictor, Entity attacker, int damage, int dFlags, string mod, string weapon, Vector3 point, Vector3 dir, string hitLoc, int timeOffset, int modelIndex, string partName)
        {
        }

        /// <summary>Called when a player enters last stand.</summary>
        public virtual void OnPlayerLastStand(Entity player, Entity inflictor, Entity attacker, int damage, string mod, string weapon, Vector3 dir, string hitLoc, int timeOffset, int deathAnimDuration)
        {
        }

        /// <summary>Called for rcon/server commands. Return true to consume the command.</summary>
        public virtual bool OnServerCommand(string command, string[] args)
        {
            return false;
        }

        /// <summary>Called for client console commands. Return true to consume the command.</summary>
        public virtual bool OnClientCommand(Entity entSender, string command, string[] args)
        {
            return false;
        }

        /// <summary>Chat hook (first generation, no eat support).</summary>
        public virtual void OnSay(Entity player, string name, string message)
        {
        }

        /// <summary>
        /// Chat hook with eat support: return <see cref="EventEat.EatScript"/>
        /// to stop the script cascade, <see cref="EventEat.EatGame"/> to also
        /// stop the engine from broadcasting the message.
        /// </summary>
        public virtual EventEat OnSay2(Entity player, string name, string message) =>
            EventEat.EatNone;

        /// <summary>
        /// Chat hook with team and message rewriting support. The message can
        /// be replaced via <paramref name="message"/>; eat flags as in
        /// <see cref="OnSay2"/>.
        /// </summary>
        public virtual EventEat OnSay3(Entity player, ChatType type, string name, ref string message) =>
            EventEat.EatNone;

        /// <summary>Called when the map is about to change.</summary>
        public virtual void OnExitLevel()
        {
        }

        /// <summary>Pump entry: raises <see cref="OnServerFrame"/> once per frame.</summary>
        internal void RunFrame()
        {
            OnServerFrame();
        }

        /// <summary>
        /// Coroutine that waits for the given connect notify forever and
        /// raises the matching event with the player it carried.
        /// </summary>
        private IEnumerator PlayerEventCoroutine(string notify, Action<Entity> raise)
        {
            Entity player = null;

            while (true)
            {
                yield return WaitTill(notify, parameters => player = parameters[0].As<Entity>());
                raise(player);
            }
        }
    }
}
