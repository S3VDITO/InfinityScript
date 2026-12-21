using System;
using System.Collections.Generic;
using System.IO;
using System.Text.RegularExpressions;

namespace BotsSpawn
{
    public class Wp
    {
        public float X, Y, Z;
        public string Type = "stand";
        public List<int> Children = new List<int>();
    }

    // Parser for ineedbots-style waypoint files (wps_<map>.gsc) + BFS navigation.
    // Pure C# - no GSC arrays, no script VM.
    public static partial class BotWaypoints
    {
        public static List<Wp> Nodes = new List<Wp>();
        public static bool Loaded;

        static readonly Regex RxOrigin = new Regex(@"waypoints\[(\d+)\]\.origin = \(([-\d.eE+]+), ([-\d.eE+]+), ([-\d.eE+]+)\)");
        static readonly Regex RxType = new Regex(@"waypoints\[(\d+)\]\.type = ""([a-z]+)""");
        static readonly Regex RxChild = new Regex(@"waypoints\[(\d+)\]\.children\[(\d+)\] = (\d+)");

        public static bool Load(string path)
        {
            try
            {
                string src = File.ReadAllText(path);
                Nodes = new List<Wp>();
                foreach (Match m in RxOrigin.Matches(src))
                {
                    int id = int.Parse(m.Groups[1].Value);
                    while (Nodes.Count <= id) Nodes.Add(new Wp());
                    Nodes[id].X = float.Parse(m.Groups[2].Value, System.Globalization.CultureInfo.InvariantCulture);
                    Nodes[id].Y = float.Parse(m.Groups[3].Value, System.Globalization.CultureInfo.InvariantCulture);
                    Nodes[id].Z = float.Parse(m.Groups[4].Value, System.Globalization.CultureInfo.InvariantCulture);
                }
                foreach (Match m in RxType.Matches(src))
                {
                    int id = int.Parse(m.Groups[1].Value);
                    if (id < Nodes.Count) Nodes[id].Type = m.Groups[2].Value;
                }
                foreach (Match m in RxChild.Matches(src))
                {
                    int id = int.Parse(m.Groups[1].Value);
                    int child = int.Parse(m.Groups[3].Value);
                    if (id < Nodes.Count && child < Nodes.Count) Nodes[id].Children.Add(child);
                }
                Loaded = Nodes.Count > 0;
                return Loaded;
            }
            catch { Loaded = false; return false; }
        }

        public static int Nearest(float x, float y, float z)
        {
            int best = -1; float bd = float.MaxValue;
            for (int i = 0; i < Nodes.Count; i++)
            {
                float dx = Nodes[i].X - x, dy = Nodes[i].Y - y, dz = Nodes[i].Z - z;
                float d = dx * dx + dy * dy + dz * dz;
                if (d < bd) { bd = d; best = i; }
            }
            return best;
        }

        // BFS shortest path (by hop count) between two nodes.
        public static List<int> Path(int from, int to)
        {
            var prev = new Dictionary<int, int>();
            var seen = new HashSet<int> { from };
            var queue = new Queue<int>();
            queue.Enqueue(from);
            while (queue.Count > 0)
            {
                int cur = queue.Dequeue();
                if (cur == to) break;
                if (cur >= Nodes.Count) continue;
                foreach (int ch in Nodes[cur].Children)
                {
                    if (seen.Contains(ch)) continue;
                    seen.Add(ch);
                    prev[ch] = cur;
                    queue.Enqueue(ch);
                }
            }
            var path = new List<int>();
            if (!prev.ContainsKey(to) && to != from) return path;
            int at = to;
            while (at != from) { path.Add(at); if (!prev.TryGetValue(at, out at)) return new List<int>(); }
            path.Reverse();
            return path;
        }
    }
}
