using System;
using System.Collections;
using System.Collections.Generic;
using System.Runtime.InteropServices;

using InfinityScript;
using ISLogger = InfinityScript.Log;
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

    // usercmd buttons (botcmd.c defines)
    public static class Btn
    {
        public const int Attack = 0x1;
        public const int Frag = 0x2;
        public const int Reload = 0x8;
        public const int Sprint = 0x20;
        public const int GoStand = 0x10000;
    }

    public class BotState
    {
        public Entity Ent;
        public bool Active;
        public List<int> Path = new List<int>();   // waypoint indices to follow
        public int StrafeDir = 1;                  // combat strafe side
        public int StrafeUntil;                    // Environment.TickCount flip time
        public int LastReload;                     // ms
        public int LastGrenade;
        public int SkillJitter;                    // per-bot aim error seed
    }

    public class BotsSpawn : BaseScript
    {
        static readonly List<BotState> Bots = new List<BotState>();
        static readonly List<Entity> Humans = new List<Entity>();
        const float AimErrorDeg = 6f;
        const float FireDist = 5000f;
        const float NodeArriveDist = 80f;

        public BotsSpawn()
        {
            PlayerConnected += OnPlayerConnected;
            PlayerDisconnected += OnPlayerDisconnected;
            AfterDelay(1, StartBrain);
        }

        private void OnPlayerConnected(Entity player)
        {
            ISLogger.Info("BOTSPAWN: connected name='{0}' entRef={1}", player.Name, player.EntRef);
            if (player.Name != null && player.Name.StartsWith("bot"))
            {
                lock (Bots) Bots.Add(new BotState { Ent = player });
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

        // The C# brain (BotBrain/BotWaypoints) is kept as the reference implementation but is
        // DISABLED at runtime: its 20Hz loop issues ~2000 GI calls/sec through mono 2.10 and
        // lags the whole server. The input-driving brain now lives natively in d3d9.dll
        // (reads gentities directly). This assembly only handles menuresponse on connects.
        private static void StartBrain()
        {
        }

        private static bool IsAlive(Entity e)
        {
            try
            {
                if (e == null || !e.IsPlayer) return false;
                Vector3 o = e.Origin;
                return o.X != 0 || o.Y != 0 || o.Z != 0;
            }
            catch { return false; }
        }

        private static Entity NearestHuman(Entity from, List<Entity> humans)
        {
            Entity best = null; float bd = float.MaxValue;
            foreach (var h in humans)
            {
                if (!IsAlive(h)) continue;
                Vector3 a = from.Origin, b = h.Origin;
                float d = Dist2(a, b);
                if (d < bd) { bd = d; best = h; }
            }
            return best;
        }

        private static float Dist2(Vector3 a, Vector3 b)
        {
            float dx = a.X - b.X, dy = a.Y - b.Y, dz = a.Z - b.Z;
            return dx * dx + dy * dy + dz * dz;
        }

        private static float Norm180(float a)
        {
            while (a > 180f) a -= 360f;
            while (a < -180f) a += 360f;
            return a;
        }

        private static Vector3 Eye(Entity e)
        {
            Vector3 o = e.Origin;
            o.Z += 40;
            return o;
        }

        // Build/repair a roam path: from the bot's nearest node to a random far node.
        private static void NewRoamPath(BotState b)
        {
            if (!BotWaypoints.Loaded) { b.Path = new List<int>(); return; }
            Vector3 o = b.Ent.Origin;
            int from = BotWaypoints.Nearest(o.X, o.Y, o.Z);
            int to = BotWaypoints.Random != null ? 0 : 0;
            to = BotWaypoints.RandomNode(from);
            b.Path = BotWaypoints.Path(from, to);
            b.Path.Insert(0, from);
        }

        // Aim angles (degrees) from eye position to a world point. IW convention:
        // forward = (cos(p)*cos(y), cos(p)*sin(y), -sin(p)).
        private static void AimAt(Vector3 from, Vector3 to, out int pitch, out int yaw)
        {
            float dx = to.X - from.X, dy = to.Y - from.Y, dz = to.Z - from.Z;
            float planar = (float)Math.Sqrt(dx * dx + dy * dy);
            float yw = (float)(Math.Atan2(dy, dx) * 180.0 / Math.PI);
            float pw = (float)(-Math.Atan2(dz, planar) * 180.0 / Math.PI);
            pitch = (int)pw;
            yaw = (int)yw;
        }

        private static IEnumerator BotBrain()
        {
            var rnd = new Random();
            for (;;)
            {
                yield return Wait(0.05f);

                List<BotState> bots; List<Entity> humans;
                lock (Bots) bots = new List<BotState>(Bots);
                lock (Humans) humans = new List<Entity>(Humans);
                int now = Environment.TickCount;

                foreach (var b in bots)
                {
                    if (b.Ent.EntRef == 0)
                    {
                        try { Vector3 o = b.Ent.Origin; ISLogger.Info("BOTORIGIN: {0},{1},{2}", o.X, o.Y, o.Z); } catch { }
                    }
                    if (!IsAlive(b.Ent))
                    {
                        if (b.Active) { BotBridge.SetActive(b.Ent.EntRef, 0); b.Active = false; b.Path = new List<int>(); }
                        continue;
                    }
                    if (!b.Active) { BotBridge.SetActive(b.Ent.EntRef, 1); b.Active = true; }

                    Entity enemy = NearestHuman(b.Ent, humans);
                    bool combat = enemy != null;
                    float dist = combat ? (float)Math.Sqrt(Dist2(Eye(b.Ent), Eye(enemy))) : float.MaxValue;

                    int buttons = 0, fwd = 0, pit = 0, yw = 0;

                    if (combat && dist < FireDist)
                    {
                        // --- COMBAT: face the enemy, fire when aligned, strafe, keep distance
                        Vector3 eye = Eye(b.Ent);
                        Vector3 tgt = Eye(enemy);
                        AimAt(eye, tgt, out pit, out yw);

                        // skill jitter
                        yw += rnd.Next(-b.SkillJitter, b.SkillJitter + 1);
                        pit += rnd.Next(-b.SkillJitter, b.SkillJitter + 1);

                        if (now > b.StrafeUntil)
                        {
                            b.StrafeDir = rnd.Next(2) == 0 ? 1 : -1;
                            b.StrafeUntil = now + 700 + rnd.Next(900);
                        }
                        fwd = dist > 1500 ? 90 : 0;

                        float yawErr = Math.Abs(Norm180(yw - (int)b.Ent.Angles.Y));
                        if (yawErr < AimErrorDeg && dist < FireDist) buttons |= Btn.Attack;

                        // frag when far-ish, occasionally
                        if (dist > 500 && dist < 2000 && now - b.LastGrenade > 8000 && rnd.Next(100) < 3)
                        {
                            buttons |= Btn.Frag;
                            b.LastGrenade = now;
                        }
                        // reload pulse after combat stretches
                        if (now - b.LastReload > 6000) { buttons |= Btn.Reload; b.LastReload = now; }
                    }
                    else if (BotWaypoints.Loaded)
                    {
                        // --- ROAM: follow waypoints toward/past the map
                        if (b.Path == null || b.Path.Count == 0)
                        {
                            NewRoamPath(b);
                        }

                        int node = b.Path.Count > 0 ? b.Path[0] : -1;
                        if (node >= 0 && node < BotWaypoints.Nodes.Count)
                        {
                            Wp w = BotWaypoints.Nodes[node];
                            Vector3 tgt = new Vector3 { X = w.X, Y = w.Y, Z = w.Z + 40 };
                            AimAt(Eye(b.Ent), tgt, out pit, out yw);

                            float dx = w.X - b.Ent.Origin.X, dy = w.Y - b.Ent.Origin.Y;
                            float planar = (float)Math.Sqrt(dx * dx + dy * dy);
                            if (planar < NodeArriveDist) b.Path.RemoveAt(0);

                            fwd = 127;
                            if (planar > 400) buttons |= Btn.Sprint;

                            // hunt: if an enemy exists, bias path goal toward them (rebuild rarely)
                            if (enemy != null && rnd.Next(200) == 0) b.Path = new List<int>();
                        }
                    }

                    BotBridge.SetInput(b.Ent.EntRef, buttons, pit, yw, fwd, 0);
                }
            }
        }
    }

    public static partial class BotWaypoints
    {
        public static Random Random = new Random();
        public static int RandomNode(int notThis)
        {
            if (Nodes.Count == 0) return 0;
            int n = Random.Next(Nodes.Count);
            if (n == notThis && Nodes.Count > 1) n = (n + 1 + Random.Next(Nodes.Count - 1)) % Nodes.Count;
            return n;
        }
    }
}
