namespace InfinityScript
{
    using System;
    using System.Collections;

    /// <summary>
    /// Coroutine plumbing: <see cref="Thread"/> keeps an <see cref="IEnumerator"/>
    /// stepping on a timer instead of a real OS thread, and the <c>WaitTill</c>
    /// family suspends a routine until a GSC notify arrives.
    /// <para>
    /// Units: <see cref="Thread"/> steps every <see cref="FrameIntervalMs"/> ms
    /// (one server frame at 20 tick/s); <see cref="Wait"/> and the timed
    /// <c>WaitTill</c> overloads take <b>seconds</b>; all waits use game time
    /// (<c>gettime</c>), so they stay in sync when the server hitches or pauses.
    /// </para>
    /// </summary>
    public static class ThreadScript
    {
        /// <summary>Step interval of threaded routines; matches the 20 tick/s server frame.</summary>
        private const int FrameIntervalMs = 50;

        /// <summary>
        /// Liveness token of the currently stepping thread. WaitTill waiters
        /// capture it on subscription so a thread that dies before its notify
        /// arrives cannot leave the waiter subscribed forever — the first
        /// notify after the thread's death self-cleans it.
        /// </summary>
        private static Func<bool> _threadAlive;

        /// <summary>Value passed to a <c>WaitTill</c> result callback when the wait times out.</summary>
        private const string TimeoutResult = "timeout";

        /// <summary>
        /// Runs <paramref name="routine"/> until it finishes, stepping it once
        /// per server frame. Exceptions are logged and end the routine.
        /// </summary>
        public static void Thread(IEnumerator routine)
        {
            bool threadActive = true;
            _threadAlive = () => threadActive;

            BaseScript.OnInterval(FrameIntervalMs, () =>
            {
                if (!threadActive)
                {
                    return false;
                }

                try
                {
                    if (!routine.Update())
                    {
                        threadActive = false;
                        _threadAlive = null;
                        return false;
                    }

                    return true;
                }
                catch (Exception ex)
                {
                    Log.Error(ex);
                    threadActive = false;
                    _threadAlive = null;
                    return false;
                }
            });
        }

        /// <summary>
        /// Like <see cref="Thread(IEnumerator)"/>, but <paramref name="endonFunc"/>
        /// is consulted on every notify: returning true keeps the routine
        /// alive, returning false ends it immediately. The routine's timer and
        /// its notify subscription are always torn down together — when the
        /// routine ends or throws, it stops listening for notifies.
        /// </summary>
        public static void Thread(IEnumerator routine, Func<int, string, Parameter[], bool> endonFunc)
        {
            bool threadActive = true;
            _threadAlive = () => threadActive;

            void NotifyWaiter(int entRef, string notify, Parameter[] parameters)
            {
                if (!threadActive)
                {
                    Notifiable.Notified -= NotifyWaiter;
                    return;
                }

                if (!endonFunc(entRef, notify, parameters))
                {
                    Stop();
                }
            }

            void Stop()
            {
                threadActive = false;
                Notifiable.Notified -= NotifyWaiter;
                _threadAlive = null;
            }

            BaseScript.OnInterval(FrameIntervalMs, () =>
            {
                if (!threadActive)
                {
                    return false;
                }

                try
                {
                    if (!routine.Update())
                    {
                        Stop();
                        return false;
                    }

                    return true;
                }
                catch (Exception ex)
                {
                    Log.Error(ex);
                    Stop();
                    return false;
                }
            });

            Notifiable.Notified += NotifyWaiter;
        }

        /// <summary>Suspends the routine for <paramref name="time"/> seconds of game time.</summary>
        public static IEnumerator Wait(float time)
        {
            int endTime = GSCFunctions.GetTime() + (int)(time * 1000);

            while (GSCFunctions.GetTime() < endTime)
            {
                yield return 0;
            }
        }

        /// <summary>Suspends the routine for roughly one server frame.</summary>
        public static IEnumerator WaitForFrame()
        {
            int endTime = GSCFunctions.GetTime() + FrameIntervalMs;

            while (GSCFunctions.GetTime() < endTime)
            {
                yield return 0;
            }
        }

        /// <summary>Suspends the routine until the level fires <paramref name="notify"/>.</summary>
        public static IEnumerator WaitTill(string notify) =>
            WaitForNotify((entRef, message, parameters) => message == notify);

        /// <summary>Suspends the routine until the level fires any of <paramref name="notifies"/>.</summary>
        public static IEnumerator WaitTill(params string[] notifies) =>
            WaitForNotify((entRef, message, parameters) => Array.IndexOf(notifies, message) >= 0);

        /// <summary>
        /// Suspends the routine until <paramref name="notify"/> arrives;
        /// its arguments are passed to <paramref name="result"/>.
        /// </summary>
        public static IEnumerator WaitTill(string notify, Action<Parameter[]> result) =>
            WaitForNotify(
                (entRef, message, parameters) => message == notify,
                (matchedNotify, matchedParameters) => result?.Invoke(matchedParameters));

        /// <summary>
        /// Suspends the routine until any of <paramref name="notifies"/>
        /// arrives; the received notify name is passed to <paramref name="result"/>.
        /// </summary>
        public static IEnumerator WaitTill(Action<string> result, params string[] notifies) =>
            WaitForNotify(
                (entRef, message, parameters) => Array.IndexOf(notifies, message) >= 0,
                (matchedNotify, matchedParameters) => result?.Invoke(matchedNotify));

        /// <summary>
        /// Suspends the routine until <paramref name="notify"/> arrives or
        /// <paramref name="time"/> seconds pass. The result callback receives
        /// the notify name on success, <see cref="TimeoutResult"/> on timeout.
        /// </summary>
        public static IEnumerator WaitTill(string notify, int time, Action<string> result = null) =>
            WaitForNotifyWithTimeout(null, notify, time, result);

        /// <summary>Suspends the routine until this entity fires <paramref name="notify"/>.</summary>
        public static IEnumerator WaitTill(this Entity entity, string notify) =>
            WaitForNotify((entRef, message, parameters) => entity.EntRef == entRef && message == notify);

        /// <summary>Suspends the routine until this entity fires any of <paramref name="notifies"/>.</summary>
        public static IEnumerator WaitTill(this Entity entity, params string[] notifies) =>
            WaitForNotify((entRef, message, parameters) => entity.EntRef == entRef && Array.IndexOf(notifies, message) >= 0);

        /// <summary>
        /// Suspends the routine until this entity fires <paramref name="notify"/>;
        /// its arguments are passed to <paramref name="result"/>.
        /// </summary>
        public static IEnumerator WaitTill(this Entity entity, string notify, Action<Parameter[]> result) =>
            WaitForNotify(
                (entRef, message, parameters) => entity.EntRef == entRef && message == notify,
                (matchedNotify, matchedParameters) => result?.Invoke(matchedParameters));

        /// <summary>
        /// Suspends the routine until this entity fires any of
        /// <paramref name="notifies"/>; the received notify name is passed to
        /// <paramref name="result"/>.
        /// </summary>
        public static IEnumerator WaitTill(this Entity entity, Action<string> result, params string[] notifies) =>
            WaitForNotify(
                (entRef, message, parameters) => entity.EntRef == entRef && Array.IndexOf(notifies, message) >= 0,
                (matchedNotify, matchedParameters) => result?.Invoke(matchedNotify));

        /// <summary>
        /// Entity variant of the timed wait: notifies from other entities do
        /// not reset the timeout.
        /// </summary>
        public static IEnumerator WaitTill(this Entity entity, string notify, int time, Action<string> result = null) =>
            WaitForNotifyWithTimeout(entity, notify, time, result);

        /// <summary>
        /// Core of every unbounded WaitTill: subscribes <paramref name="isMatch"/>
        /// to the global notify stream and yields until it matches. On match
        /// the waiter unsubscribes itself before <paramref name="onMatch"/>
        /// runs, so a throwing callback cannot receive the notify twice.
        /// </summary>
        private static IEnumerator WaitForNotify(Func<int, string, Parameter[], bool> isMatch, Action<string, Parameter[]> onMatch = null)
        {
            bool isWaiting = true;
            Func<bool> threadAlive = _threadAlive;

            void NotifyWaiter(int entRef, string notify, Parameter[] parameters)
            {
                if (!isWaiting)
                {
                    return;
                }

                // The owning thread died before the notify arrived: detach —
                // the coroutine it would resume no longer runs.
                if (threadAlive != null && !threadAlive())
                {
                    Notifiable.Notified -= NotifyWaiter;
                    isWaiting = false;
                    return;
                }

                if (!isMatch(entRef, notify, parameters))
                {
                    return;
                }

                Notifiable.Notified -= NotifyWaiter;
                isWaiting = false;
                onMatch?.Invoke(notify, parameters);
            }

            Notifiable.Notified += NotifyWaiter;

            while (isWaiting)
            {
                yield return 0;
            }
        }

        /// <summary>
        /// Core of the timed WaitTill overloads. The waiter unsubscribes
        /// itself on match; on timeout it is unsubscribed here and
        /// <see cref="TimeoutResult"/> is reported.
        /// </summary>
        private static IEnumerator WaitForNotifyWithTimeout(Entity entity, string notify, int time, Action<string> result)
        {
            bool isWaiting = true;
            Func<bool> threadAlive = _threadAlive;

            void NotifyWaiter(int entRef, string message, Parameter[] parameters)
            {
                if (!isWaiting)
                {
                    return;
                }

                if (threadAlive != null && !threadAlive())
                {
                    Notifiable.Notified -= NotifyWaiter;
                    isWaiting = false;
                    return;
                }
                if (entity != null && entity.EntRef != entRef)
                {
                    return;
                }

                if (message != notify)
                {
                    return;
                }

                Notifiable.Notified -= NotifyWaiter;
                isWaiting = false;
            }

            int endTime = GSCFunctions.GetTime() + (time * 1000);

            Notifiable.Notified += NotifyWaiter;

            while (isWaiting && GSCFunctions.GetTime() < endTime)
            {
                yield return 0;
            }

            if (isWaiting)
            {
                // Timed out without a match: detach the waiter and report it.
                Notifiable.Notified -= NotifyWaiter;
                result?.Invoke(TimeoutResult);
            }
            else
            {
                result?.Invoke(notify);
            }
        }

        /// <summary>
        /// Steps a routine one logical step, recursing into nested
        /// <c>yield return</c>'d enumerators.
        /// </summary>
        private static bool Update(this IEnumerator routine)
        {
            if ((!(routine.Current is IEnumerator enumerator) || !MoveNext(enumerator)) && !routine.MoveNext())
            {
                return false;
            }

            return true;
        }

        private static bool MoveNext(IEnumerator routine) =>
            (routine.Current is IEnumerator enumerator && MoveNext(enumerator)) || routine.MoveNext();
    }
}
