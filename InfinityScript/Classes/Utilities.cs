#pragma warning disable SA1310 // Field names should not contain underscore

namespace InfinityScript
{
    using System;
    using System.Runtime.InteropServices;
    using System.Text;

    using static InfinityScript.GSCFunctions;

    /// <summary>
    /// Server administration helpers: raw memory reads of engine cvars
    /// (gravity/speed/jump height), string-table lookups for faction and
    /// killstreak data, and wrappers around server commands.
    /// </summary>
    public static class Utilities
    {
        private const string FACTION_STRING_TABLE = "mp/factionTable.csv";
        private const string KILLSTREAK_STRING_TABLE = "mp/killstreakTable.csv";
        private const string PERKS_STRING_TABLE = "mp/perktable.csv";

        private const byte FACTION_REF_COL = 0;
        private const byte FACTION_NAME_COL = 1;
        private const byte FACTION_SHORT_NAME_COL = 2;
        private const byte FACTION_ELIMINATED_COL = 3;
        private const byte FACTION_FORFEITED_COL = 4;
        private const byte FACTION_ICON_COL = 5;
        private const byte FACTION_HUD_ICON_COL = 6;
        private const byte FACTION_VOICE_PREFIX_COL = 7;
        private const byte FACTION_SPAWN_MUSIC_COL = 8;
        private const byte FACTION_WIN_MUSIC_COL = 9;
        private const byte FACTION_FLAG_MODEL_COL = 10;
        private const byte FACTION_FLAG_CARRY_MODEL_COL = 11;
        private const byte FACTION_FLAG_ICON_COL = 12;
        private const byte FACTION_FLAG_FX_COL = 13;
        private const byte FACTION_COLOR_R_COL = 14;
        private const byte FACTION_COLOR_G_COL = 15;
        private const byte FACTION_COLOR_B_COL = 16;
        private const byte FACTION_HEAD_ICON_COL = 17;
        private const byte FACTION_CRATE_MODEL_COL = 18;
        private const byte FACTION_DEPLOY_MODEL_COL = 19;

        private const byte KILLSTREAK_NAME_COLUMN = 1;
        private const byte KILLSTREAK_KILLS_COLUMN = 4;
        private const byte KILLSTREAK_EARNED_HINT_COLUMN = 6;
        private const byte KILLSTREAK_SOUND_COLUMN = 7;
        private const byte KILLSTREAK_EARN_DIALOG_COLUMN = 8;
        private const byte KILLSTREAK_ENEMY_USE_DIALOG_COLUMN = 11;
        private const byte KILLSTREAK_WEAPON_COLUMN = 12;
        private const byte KILLSTREAK_ICON_COLUMN = 14;
        private const byte KILLSTREAK_OVERHEAD_ICON_COLUMN = 15;
        private const byte KILLSTREAK_DPAD_ICON_COLUMN = 16;

        private const byte PERK_REF_COL = 1;
        private const byte PERK_RESULT_COL = 8;

        // ---- Engine global cvars, read/written through raw addresses ----------
        // (IW5, TeknoMW3 build; binary layout, not API).
        private const int GravityAddress = 0x4768C6;
        private const int SpeedAddress = 0x4760EA;
        private const int JumpHeightAddress = 0x6DA708;

        /// <summary>Damage threshold (in units) at which falling starts to hurt.</summary>
        private const int FallDamageNormal = 128;

        /// <summary>Fall damage threshold used to effectively disable fall damage.</summary>
        private const int FallDamageDisabled = 999999;

        /// <summary>Address of the fall damage threshold float.</summary>
        private const int FallDamageAddress = 0x6D9634;

        // Voice chat prefix slots in the client structs, one address per faction.
        private const int AxisVoicePrefixAddressRus = 0x22A6A665;
        private const int AxisVoicePrefixAddressAfrica = 0x22A6A783;
        private const int AxisVoicePrefixAddressMakarov = 0x22A6A881;
        private const int AlliesVoicePrefixAddressDelta = 0x22A6AB66;
        private const int AlliesVoicePrefixAddressGign = 0x22A6AC61;
        private const int AlliesVoicePrefixAddressSas = 0x22A6A95E;
        private const int AlliesVoicePrefixAddressPmc = 0x22A6AA5E;

        /// <summary>Server gravity value.</summary>
        public static unsafe int Gravity
        {
            get => *(int*)(IntPtr)GravityAddress;
            set => *(int*)(IntPtr)GravityAddress = value;
        }

        /// <summary>Server movement speed value.</summary>
        public static unsafe int Speed
        {
            get => *(int*)(IntPtr)SpeedAddress;
            set => *(int*)(IntPtr)SpeedAddress = value;
        }

        /// <summary>Server jump height value.</summary>
        public static unsafe float JumpHeight
        {
            get => *(float*)(IntPtr)JumpHeightAddress;
            set => *(float*)(IntPtr)JumpHeightAddress = value;
        }

        /// <summary>Enables or disables fall damage by rewriting the damage threshold.</summary>
        public static bool FallDamage
        {
            set
            {
                float threshold = value ? FallDamageNormal : FallDamageDisabled;
                WriteFloat(FallDamageAddress, threshold);
            }
        }

        /// <summary>Display name of the given faction (<c>allies</c>/<c>axis</c>).</summary>
        public static string GetTeamName(string team) => LookupFaction(team, FACTION_NAME_COL, iString: true);

        /// <summary>Short display name of the given faction.</summary>
        public static string GetTeamShortName(string team) => LookupFaction(team, FACTION_SHORT_NAME_COL, iString: true);

        /// <summary>Message shown when the faction is eliminated.</summary>
        public static string GetTeamEliminatedString(string team) => LookupFaction(team, FACTION_ELIMINATED_COL, iString: true);

        /// <summary>Message shown when the faction forfeits.</summary>
        public static string GetTeamForfeitedString(string team) => LookupFaction(team, FACTION_FORFEITED_COL, iString: true);

        /// <summary>Faction emblem shader name.</summary>
        public static string GetTeamIcon(string team) => LookupFaction(team, FACTION_ICON_COL);

        /// <summary>Faction emblem shader for HUD use.</summary>
        public static string GetTeamHudIcon(string team) => LookupFaction(team, FACTION_HUD_ICON_COL);

        /// <summary>Faction head icon shader.</summary>
        public static string GetTeamHeadIcon(string team) => LookupFaction(team, FACTION_HEAD_ICON_COL);

        /// <summary>Voice line prefix used by faction announcers.</summary>
        public static string GetTeamVoicePrefix(string team) => LookupFaction(team, FACTION_VOICE_PREFIX_COL);

        /// <summary>Music played at faction spawn.</summary>
        public static string GetTeamSpawnMusic(string team) => LookupFaction(team, FACTION_SPAWN_MUSIC_COL);

        /// <summary>Music played on faction victory.</summary>
        public static string GetTeamWinMusic(string team) => LookupFaction(team, FACTION_WIN_MUSIC_COL);

        /// <summary>Model of the faction's flag.</summary>
        public static string GetTeamFlagModel(string team) => LookupFaction(team, FACTION_FLAG_MODEL_COL);

        /// <summary>Model of the carried faction flag.</summary>
        public static string GetTeamFlagCarryModel(string team) => LookupFaction(team, FACTION_FLAG_CARRY_MODEL_COL);

        /// <summary>HUD icon of the faction's flag.</summary>
        public static string GetTeamFlagIcon(string team) => LookupFaction(team, FACTION_FLAG_ICON_COL);

        /// <summary>Effect attached to the faction's flag.</summary>
        public static string GetTeamFlagFX(string team) => LookupFaction(team, FACTION_FLAG_FX_COL);

        /// <summary>RGB color associated with the faction (values 0–1).</summary>
        public static Vector3 GetTeamColor(string team) =>
            new Vector3(
                Convert.ToSingle(LookupFaction(team, FACTION_COLOR_R_COL)),
                Convert.ToSingle(LookupFaction(team, FACTION_COLOR_G_COL)),
                Convert.ToSingle(LookupFaction(team, FACTION_COLOR_B_COL)));

        /// <summary>Model of the faction's care package crate.</summary>
        public static string GetTeamCrateModel(string team) => LookupFaction(team, FACTION_CRATE_MODEL_COL);

        /// <summary>Model used when the faction deploys.</summary>
        public static string GetTeamDeployModel(string team) => LookupFaction(team, FACTION_DEPLOY_MODEL_COL);

        /// <summary>Hint text shown when the killstreak is earned.</summary>
        public static string GetKillstreakHint(string streakName) => TableLookupIString(KILLSTREAK_STRING_TABLE, KILLSTREAK_NAME_COLUMN, streakName, KILLSTREAK_EARNED_HINT_COLUMN);

        /// <summary>Whether enemies are notified when the killstreak is used.</summary>
        public static bool GetKillstreakInformEnemy(string streakName) => Convert.ToInt32(TableLookup(KILLSTREAK_STRING_TABLE, KILLSTREAK_NAME_COLUMN, streakName, KILLSTREAK_ENEMY_USE_DIALOG_COLUMN)) > 0;

        /// <summary>Sound played when the killstreak activates.</summary>
        public static string GetKillstreakSound(string streakName) => TableLookup(KILLSTREAK_STRING_TABLE, KILLSTREAK_NAME_COLUMN, streakName, KILLSTREAK_SOUND_COLUMN);

        /// <summary>Dialog line played when the killstreak is earned.</summary>
        public static string GetKillstreakDialog(string streakName) => TableLookup(KILLSTREAK_STRING_TABLE, KILLSTREAK_NAME_COLUMN, streakName, KILLSTREAK_EARN_DIALOG_COLUMN);

        /// <summary>Weapon granted by the killstreak, if any.</summary>
        public static string GetKillstreakWeapon(string streakName) => TableLookup(KILLSTREAK_STRING_TABLE, KILLSTREAK_NAME_COLUMN, streakName, KILLSTREAK_WEAPON_COLUMN);

        /// <summary>HUD icon of the killstreak.</summary>
        public static string GetKillstreakIcon(string streakName) => TableLookup(KILLSTREAK_STRING_TABLE, KILLSTREAK_NAME_COLUMN, streakName, KILLSTREAK_ICON_COLUMN);

        /// <summary>Overhead icon shown above killstreak owners.</summary>
        public static string GetKillstreakCrateIcon(string streakName) => TableLookup(KILLSTREAK_STRING_TABLE, KILLSTREAK_NAME_COLUMN, streakName, KILLSTREAK_OVERHEAD_ICON_COLUMN);

        /// <summary>D-pad icon of the killstreak.</summary>
        public static string GetKillstreakDpadIcon(string streakName) => TableLookup(KILLSTREAK_STRING_TABLE, KILLSTREAK_NAME_COLUMN, streakName, KILLSTREAK_DPAD_ICON_COLUMN);

        /// <summary>Zero-based row index of the killstreak in the table, -1 when unknown.</summary>
        public static int GetKillstreakIndex(string streakName) => TableLookupRowNum(KILLSTREAK_STRING_TABLE, KILLSTREAK_NAME_COLUMN, streakName) - 1;

        /// <summary>Enemy-voice variant of the earn dialog ("achieve" lines → "enemy").</summary>
        public static string GetKillstreakEnemySound(string streakName) => GetKillstreakDialog(streakName).Replace("achieve", "enemy");

        /// <summary>Returns the upgraded version of the perk, or the perk itself when none exists.</summary>
        public static string UpgradePerk(string perkName) => TableLookup(PERKS_STRING_TABLE, PERK_REF_COL, perkName, PERK_RESULT_COL);

        /// <summary>Executes a server console command.</summary>
        public static void ExecuteCommand(string command) => GameInterface.Cbuf_AddText(command + "\n");

        /// <summary>Formats and executes a server console command.</summary>
        public static void ExecuteCommand(string format, params object[] args) => ExecuteCommand(string.Format(format, args));

        /// <summary>Sends a chat message from "console" to the player.</summary>
        public static void SayTo(Entity ent, string message) => SayTo(ent.EntRef, message);

        /// <summary>Sends a chat message from "console" to the client slot.</summary>
        public static void SayTo(int entref, string message) => SayTo(entref, "console", message);

        /// <summary>Sends a chat message from the given sender name to the player.</summary>
        public static void SayTo(Entity ent, string name, string message) => SayTo(ent.EntRef, name, message);

        /// <summary>Sends a chat message from the given sender name to the client slot.</summary>
        public static void SayTo(int entref, string name, string message) => RawSayTo(entref, name + ": " + message);

        /// <summary>Sends a chat message from "console" to all players.</summary>
        public static void SayAll(string message) => SayAll("console", message);

        /// <summary>Sends a chat message from the given sender name to all players.</summary>
        public static void SayAll(string name, string message) => RawSayAll(name + ": " + message);

        /// <summary>Sends a raw server command to all clients.</summary>
        public static void RawSayAll(string message) => GameInterface.SV_GameSendServerCommand(-1, -1, message);

        /// <summary>Sends a raw server command to one player.</summary>
        public static void RawSayTo(Entity ent, string message) => RawSayTo(ent.EntRef, message);

        /// <summary>Sends a raw server command to the client slot.</summary>
        public static void RawSayTo(int entref, string message) => GameInterface.SV_GameSendServerCommand(entref, -1, message);

        /// <summary>Sends a server command with an id to the player's client.</summary>
        public static void GameSendServerCommand(this Entity ent, int id, string message) => GameInterface.SV_GameSendServerCommand(ent.EntRef, id, message);

        /// <summary>True when the entity still exists in the engine's entity table.</summary>
        public static bool IsEntityDefined(Entity ent) => ent != null && GetEntByNum(ent.EntRef) != null;

        /// <summary>
        /// Toggles write-protection of a server executable section (0 = ".text").
        /// Pass <c>true</c> to protect, <c>false</c> to unprotect for patching.
        /// The server unprotects ".text" automatically around Mono/Script calls.
        /// </summary>
        [DllImport("TeknoMW3S.dll", EntryPoint = "GI_SetSectionProtection")]
        public static extern bool SetSectionProtection(int section, bool protect);

        /// <summary>Prints a line into the server console window.</summary>
        public static void PrintToConsole(string text) => GameInterface.Print(text + "\n");

        /// <summary>
        /// Rewrites the voice-announcer prefix for a whole faction. The prefix
        /// must be one of the built-in factions' (<c>"RU_"</c>, <c>"AF_"</c>,
        /// <c>"IC_"</c>, <c>"US_"</c>, <c>"FR_"</c>, <c>"UK_"</c>, <c>"PC_"</c>);
        /// arbitrary prefixes would overflow the fixed client buffers.
        /// </summary>
        public static unsafe void ChangeLeaderVoice(string team, string prefix)
        {
            switch (prefix)
            {
                case "RU_":
                case "AF_":
                case "IC_":
                case "US_":
                case "FR_":
                case "UK_":
                case "PC_":
                    // all ok, going next
                    break;
                default:
                    throw new ArgumentException("Invalid prefix voice");
            }

            byte[] bytePrefix = Encoding.ASCII.GetBytes(prefix);

            switch (team)
            {
                case "axis":
                    WritePrefix(bytePrefix, AxisVoicePrefixAddressRus);     // RU_ (Spetsnaz)
                    WritePrefix(bytePrefix, AxisVoicePrefixAddressAfrica);  // AF_ (Africa militia)
                    WritePrefix(bytePrefix, AxisVoicePrefixAddressMakarov); // IC_ (Inner Circle)
                    return;
                case "allies":
                    WritePrefix(bytePrefix, AlliesVoicePrefixAddressDelta); // US_ (Delta Force)
                    WritePrefix(bytePrefix, AlliesVoicePrefixAddressGign);  // FR_ (GIGN)
                    WritePrefix(bytePrefix, AlliesVoicePrefixAddressSas);   // UK_ (SAS)
                    WritePrefix(bytePrefix, AlliesVoicePrefixAddressPmc);   // PC_ (PMC)
                    return;
                default:
                    throw new ArgumentException("Invalid team");
            }
        }

        /// <summary>
        /// One row lookup in the faction table. <paramref name="team"/> is the
        /// short faction id (<c>allies</c>/<c>axis</c>) mapped to its table
        /// reference via the map's <c>&lt;team&gt;char</c> dvar.
        /// </summary>
        private static string LookupFaction(string team, byte column, bool iString = false)
        {
            string factionRef = GetMapCustom(team + "char");

            return iString
                ? TableLookupIString(FACTION_STRING_TABLE, FACTION_REF_COL, factionRef, column)
                : TableLookup(FACTION_STRING_TABLE, FACTION_REF_COL, factionRef, column);
        }

        /// <summary>Writes the 4 bytes of a float little-endian at the raw address.</summary>
        private static unsafe void WriteFloat(int address, float value)
        {
            byte[] bytes = BitConverter.GetBytes(value);

            for (int i = 0; i < bytes.Length; i++)
            {
                Marshal.WriteByte((IntPtr)address, i, bytes[i]);
            }
        }

        /// <summary>Copies the prefix bytes at the raw address (fixed 3-char slot).</summary>
        private static void WritePrefix(byte[] prefix, int address)
        {
            for (int i = 0; i < prefix.Length; i++)
            {
                Marshal.WriteByte((IntPtr)address, i, prefix[i]);
            }
        }
    }
}
