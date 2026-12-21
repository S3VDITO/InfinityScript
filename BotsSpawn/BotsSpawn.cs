using System;
using System.Collections;

using InfinityScript;
using static InfinityScript.ThreadScript;

namespace BotsSpawn
{
    // Auto-join the DLL-side test clients (bot1..bot10, client slots 0-9) into the game:
    // menuresponse team + class0 -> they spawn as regular players (standing targets).
    public class BotsSpawn : BaseScript
    {
        public BotsSpawn()
        {
            PlayerConnected += OnPlayerConnected;
        }

        private void OnPlayerConnected(Entity player)
        {
            if (!player.Name.StartsWith("bot"))
                return;   // humans pass through

            Thread(BotJoin(player), (entRef, notify, paras) =>
            {
                return !(player.EntRef == entRef && notify == "disconnect");
            });
        }

        private static IEnumerator BotJoin(Entity bot)
        {
            yield return Wait(3);   // let the stock connect flow settle

            bot.Notify("menuresponse", "team_marinesopfor", "autoassign");
            yield return Wait(1);
            bot.Notify("menuresponse", "changeclass", "class0");
        }
    }
}
