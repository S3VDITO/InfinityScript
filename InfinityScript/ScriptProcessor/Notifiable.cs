namespace InfinityScript
{
    using System;
    using System.Collections.Generic;

    /// <summary>
    /// Global scheduler for timers and GSC notifies. There is exactly one
    /// instance of each queue per server process: <see cref="SHManager.RunFrame"/>
    /// drains both once per frame, no matter how many scripts are loaded.
    /// Scripts subscribe to delivers via the <see cref="Notified"/> event.
    /// </summary>
    public abstract class Notifiable
    {
        private static readonly List<ScriptTimer> Timers = new List<ScriptTimer>();
        private static readonly List<NotifyData> PendingNotifys = new List<NotifyData>();

        /// <summary>
        /// Raised for every notify dispatched in the current frame:
        /// entity reference (-1 for level notifies), notify name, arguments.
        /// </summary>
        public static event Action<int, string, Parameter[]> Notified;

        internal static void AddTimer(ScriptTimer timer) =>
            Timers.Add(timer);

        /// <summary>
        /// Clears all timers and queued notifies. Called at map boundaries —
        /// script instances reload for the next map and re-register what they
        /// need, so timers fired into dead scripts cannot accumulate.
        /// </summary>
        internal static void Reset()
        {
            Timers.Clear();
            PendingNotifys.Clear();
        }

        internal static void QueueNotify(int entity, string type, Parameter[] paras)
        {
            if (Notified == null)
            {
                return;
            }

            PendingNotifys.Add(new NotifyData()
            {
                Ent = entity,
                Type = type,
                Parameters = paras,
            });
        }

        /// <summary>
        /// Dispatches every notify queued during the frame. Handlers are
        /// invoked one by one so a failing handler cannot block the others;
        /// its exception is logged and delivery continues.
        /// </summary>
        internal static void ProcessNotifications()
        {
            var notifys = PendingNotifys.ToArray();
            PendingNotifys.Clear();

            foreach (var notify in notifys)
            {
                var handlers = Notified;

                if (handlers == null)
                {
                    continue;
                }

                foreach (Action<int, string, Parameter[]> handler in handlers.GetInvocationList())
                {
                    try
                    {
                        handler(notify.Ent, notify.Type, notify.Parameters);
                    }
                    catch (Exception ex)
                    {
                        Log.Error($"Exception during handling of notify event {notify.Type} on entity {notify.Ent}: {ex}");
                    }
                }
            }
        }

        /// <summary>
        /// Fires every timer whose trigger time has passed. A timer stays
        /// scheduled while its callback returns true; one-shot timers
        /// (<see cref="ScriptTimer.OneShotInterval"/>) and callbacks returning
        /// false are removed. A timer whose callback throws is removed and the
        /// exception logged, so one broken timer cannot starve the rest.
        /// </summary>
        internal static void ProcessTimers()
        {
            // Timers run against the level, not against a script entity.
            Function.SetEntRef(-1);
            int currentTime = GSCFunctions.GetTime();

            foreach (var timer in Timers.ToArray())
            {
                if (currentTime < timer.TriggerTime)
                {
                    continue;
                }

                try
                {
                    bool keep = timer.Func();

                    if (!keep || timer.Interval == ScriptTimer.OneShotInterval)
                    {
                        Timers.Remove(timer);
                    }
                    else
                    {
                        timer.TriggerTime = currentTime + timer.Interval;
                    }
                }
                catch (Exception ex)
                {
                    Log.Error($"Error during handling timer: {ex}");
                    Timers.Remove(timer);
                }
            }
        }

        private struct NotifyData
        {
            public int Ent;
            public string Type;
            public Parameter[] Parameters;
        }

        internal class ScriptTimer
        {
            /// <summary>Interval value marking a timer that fires exactly once.</summary>
            internal const int OneShotInterval = -1;

            public Func<bool> Func { get; set; }

            /// <summary>Game time (ms) at which the timer fires next.</summary>
            public int TriggerTime { get; set; }

            /// <summary>Repeat interval in ms; <see cref="OneShotInterval"/> for one-shot timers.</summary>
            public int Interval { get; set; }
        }
    }
}
