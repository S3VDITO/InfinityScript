namespace InfinityScript
{
    using System;
    using System.Collections.Generic;

    public abstract class Notifiable
    {
        // Timers and notifies are global: they are processed exactly once per server frame
        // (see SHManager.RunFrame), regardless of how many scripts are loaded.
        private static readonly List<ScriptTimer> Timers = new List<ScriptTimer>();
        private static readonly List<NotifyData> PendingNotifys = new List<NotifyData>();

        public static event Action<int, string, Parameter[]> Notified;

        internal static void AddTimer(ScriptTimer timer) =>
            Timers.Add(timer);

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

        internal static void ProcessNotifications()
        {
            var notifys = PendingNotifys.ToArray();
            PendingNotifys.Clear();

            foreach (var notify in notifys)
            {
                var handlers = Notified;

                if (handlers == null)
                {
                    return;
                }

                // Invoke each handler separately so one failing handler doesn't block the rest.
                foreach (Action<int, string, Parameter[]> handler in handlers.GetInvocationList())
                {
                    try
                    {
                        handler(notify.Ent, notify.Type, notify.Parameters);
                    }
                    catch (Exception ex)
                    {
                        Log.Write(LogLevel.Error, "Exception during handling of notify event {0} on entity {1}: {2}", notify.Type, notify.Ent, ex.ToString());
                    }
                }
            }
        }

        internal static void ProcessTimers()
        {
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

                    if (!keep || timer.Interval == -1)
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
                    Log.Write(LogLevel.Error, "Error during handling timer: {0}", ex.ToString());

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
            public Func<bool> Func { get; set; }

            public int TriggerTime { get; set; }

            public int Interval { get; set; }
        }
    }
}
