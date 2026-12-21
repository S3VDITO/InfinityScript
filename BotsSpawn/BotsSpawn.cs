using System;

using InfinityScript;
using ISLogger = InfinityScript.Log;

namespace BotsSpawn
{
    // Auto-join the DLL-side test clients (bot1..bot10, client slots 0-9) into the game:
    // menuresponse team + class0 -> they spawn as regular players.
    // NOTE: Thread(coroutine, predicate) does not progress in this InfinityScript build -
    // timers (AfterDelay) pump reliably, so the join flow uses AfterDelay only.
    public class BotsSpawn : BaseScript
    {
        public BotsSpawn()
        {
            PlayerConnected += OnPlayerConnected;
        }

        private void OnPlayerConnected(Entity player)
        {
            ISLogger.Info("BOTSPAWN: connected name='{0}' entRef={1}", player.Name, player.EntRef);
            if (player.Name == null || !player.Name.StartsWith("bot"))
                return;   // humans pass through

            Entity bot = player;
            AfterDelay(3000, () =>
            {
                try
                {
                    ISLogger.Info("BOTSPAWN: menuresponse team -> {0}", bot.Name);
                    bot.Notify("menuresponse", "team_marinesopfor", "autoassign");
                }
                catch (Exception e) { ISLogger.Info("BOTSPAWN ERR1: {0}", e.Message); }

                AfterDelay(1000, () =>
                {
                    try
                    {
                        ISLogger.Info("BOTSPAWN: menuresponse class -> {0}", bot.Name);
                        bot.Notify("menuresponse", "changeclass", "class0");
                    }
                    catch (Exception e) { ISLogger.Info("BOTSPAWN ERR2: {0}", e.Message); }
                });
            });
        }
    }
}
