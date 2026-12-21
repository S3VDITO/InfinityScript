using System;
using System.Collections;
using System.Runtime.InteropServices;
using System.Collections.Generic;

using InfinityScript;
using static InfinityScript.ThreadScript;

namespace BotsSpawn
{
    // P/Invoke bridge into our d3d9.dll (the same module the server process already has
    // loaded): writes the per-bot command block consumed by SV_BotUsercmd every frame.
    public static class BotBridge
    {
        [DllImport("d3d9.dll", EntryPoint = "Bot_SetInput", CallingConvention = CallingConvention.Cdecl)]
        public static extern void SetInput(int clientNum, int buttons, int pitch, int yaw, int forward, int right);

        [DllImport("d3d9.dll", EntryPoint = "Bot_SetActive", CallingConvention = CallingConvention.Cdecl)]
        public static extern void SetActive(int clientNum, int active);
    }

    public class BotState
    {
        public Entity Ent;
        public bool Active;
    }

    // Auto-join + brain: bots (client slots 0-9) join a team via menuresponse and then hunt
    // the nearest non-bot player (aim + shoot + run at them). No GSC arrays involved: all
    // state is plain C#.
    public class BotsSpawn : BaseScript
    {
        static readonly List<BotState> Bots = new List<BotState>();
        static readonly List<Entity> Humans = new List<Entity>();
        const float AimErrorDeg = 6f;
        const float FireDist = 5000f;

        public BotsSpawn()
        {
            PlayerConnected += OnPlayerConnected;
            PlayerDisconnected += OnPlayerDisconnected;
            AfterDelay(1, StartBrain);
        }

        private void OnPlayerConnected(Entity player)
        {
            if (player.Name != null && player.Name.StartsWith("bot"))
            {
                lock (Bots) Bots.Add(new BotState { Ent = player, Active = false });
            }
            else
            {
                lock (Humans) Humans.Add(player);
            }
        }

        private void OnPlayerDisconnected(Entity player)
        {
            lock (Bots) Bots.RemoveAll(b => b.Ent.EntRef == player.EntRef);
            lock (Humans) Humans.RemoveAll(h => h.EntRef == player.EntRef);
        }

        private static void StartBrain()
        {
            Thread(BotBrain());
        }

        private static IEnumerator BotBrain()
        {
            for (;;)
            {
                yield return Wait(0.05f);

                List<BotState> bots; List<Entity> humans;
                lock (Bots) bots = new List<BotState>(Bots);
                lock (Humans) humans = new List<Entity>(Humans);

                foreach (var b in bots)
                {
                    if (b.Active && !IsAlive(b.Ent))
                    {
                        BotBridge.SetActive(b.Ent.EntRef, 0);
                        b.Active = false;
                    }
                    if (!b.Active || !IsAlive(b.Ent))
                        continue;

                    Entity target = NearestHuman(b.Ent, humans);
                    if (target == null)
                    {
                        BotBridge.SetInput(b.Ent.EntRef, 0, 0, 0, 0, 0);
                        continue;
                    }

                    Vector3 from = b.Ent.Origin; from.Z += 40;
                    Vector3 to = target.Origin; to.Z += 40;
                    float dx = to.X - from.X, dy = to.Y - from.Y, dz = to.Z - from.Z;
                    float planar = (float)Math.Sqrt(dx * dx + dy * dy);
                    float dist = (float)Math.Sqrt(planar * planar + dz * dz);

                    // IW/GSC convention: forward = (cos(p)*cos(y), cos(p)*sin(y), -sin(p))
                    float yaw = (float)(Math.Atan2(dy, dx) * 180.0 / Math.PI);
                    float pitch = (float)(-Math.Asin(dz / Math.Max(dist, 1f)) * 180.0 / Math.PI);

                    // current view -> aim error
                    Vector3 cur = b.Ent.Angles;
                    float yawErr = Norm180(yaw - cur.Y);
                    float pitchErr = Norm180(pitch - cur.X);

                    int buttons = 0;
                    if (Math.Abs(yawErr) < AimErrorDeg && Math.Abs(pitchErr) < AimErrorDeg && dist < FireDist)
                        buttons = 1;   // fire

                    int fwd = planar > 100 ? 127 : 0;
                    BotBridge.SetInput(b.Ent.EntRef, buttons, (int)pitch, (int)yaw, fwd, 0);
                }
            }
        }

        private static bool IsAlive(Entity e)
        {
            try
            {
                if (e == null || !e.IsPlayer) return false;
                Vector3 o = e.Origin;
                return o.X != 0 || o.Y != 0 || o.Z != 0;   // zero origin = not in world yet
            }
            catch { return false; }
        }

        private static Entity NearestHuman(Entity from, List<Entity> humans)
        {
            Entity best = null; float bestD = float.MaxValue;
            foreach (var h in humans)
            {
                if (!IsAlive(h)) continue;
                Vector3 a = from.Origin, b = h.Origin;
                float dx = a.X - b.X, dy = a.Y - b.Y;
                float d = dx * dx + dy * dy;
                if (d < bestD) { bestD = d; best = h; }
            }
            return best;
        }

        private static float Norm180(float a)
        {
            while (a > 180f) a -= 360f;
            while (a < -180f) a += 360f;
            return a;
        }
    }
}
