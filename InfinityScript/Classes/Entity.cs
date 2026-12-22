namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Globalization;
    using System.Net;
    using System.Text;

    /// <summary>
    /// Wrapper around one slot of the game's entity table: players, missiles,
    /// script models, or the level itself (<see cref="Level"/>). Instances are
    /// cached per entref so script-side string fields persist across reads.
    /// <para>
    /// VM field ids used by the properties are engine constants (0–13 base
    /// fields, 24576+ player fields) and must never be renumbered.
    /// </para>
    /// </summary>
    public class Entity : Notifiable
    {
        /// <summary>Entref of the special "level" entity used for level scripts.</summary>
        private const int LevelEntRef = 2046;

        // ---- Entity VM field ids (engine contract)
        private const int FieldCodeClassname = 0;
        private const int FieldClassname = 1;
        private const int FieldOrigin = 2;
        private const int FieldModel = 3;
        private const int FieldSpawnFlags = 4;
        private const int FieldTarget = 5;
        private const int FieldTargetName = 6;
        private const int FieldCount = 7;
        private const int FieldHealth = 8;
        private const int FieldDmg = 9;
        private const int FieldAngles = 10;
        private const int FieldBirthTime = 11;
        private const int FieldLinkName = 12;
        private const int FieldSlideVelocity = 13;

        private const int FieldName = 24576;
        private const int FieldSessionTeam = 24577;
        private const int FieldSessionState = 24578;
        private const int FieldMaxHealth = 24579;
        private const int FieldScore = 24580;
        private const int FieldDeaths = 24581;
        private const int FieldStatusIcon = 24582;
        private const int FieldHeadIcon = 24583;
        private const int FieldHeadIconTeam = 24584;
        private const int FieldKills = 24585;
        private const int FieldAssists = 24586;
        private const int FieldHasRadar = 24587;
        private const int FieldIsRadarBlocked = 24588;

        // ---- Client struct memory layout (IW5, TeknoMW3 build)
        // Size of one client struct and offsets of the writable name fields
        // inside it. These addresses are binary layout, not API.
        private const int ClientStructSize = 0x38A4;
        private const int ClientNameOffset1 = 0x1AC5490;
        private const int ClientNameOffset2 = 0x1AC5508;
        private const int ClientClanTagOffset = 0x1AC5564;
        private const int ClientCardTitleOffset = 0x1AC5548;

        /// <summary>Max length (excluding terminator) of the player name fields.</summary>
        private const int MaxNameLength = 15;
        private const int MaxClanTagLength = 7;
        private const int MaxCardTitleLength = 25;

        // One Entity object per entref, so script-side fields (SetField(string, ...)) persist.
        private static readonly Dictionary<int, Entity> EntityCache = new Dictionary<int, Entity>();

        private Dictionary<string, Parameter> _privateFields = new Dictionary<string, Parameter>();

        private Entity(int entRef)
        {
            EntRef = entRef;
        }

        /// <summary>The special level entity; the receiver for level scripts and notifies.</summary>
        public static Entity Level { get; } = GetEntity(LevelEntRef);

        /// <summary>Packed engine reference: client number and slot id.</summary>
        public int EntRef { get; }

        /// <summary>True while the entity is alive (GSC <c>isalive</c>).</summary>
        public bool IsAlive =>
            GSCFunctions.IsAlive(this);

        /// <summary>True when the entity is a player slot.</summary>
        public bool IsPlayer =>
            GSCFunctions.IsPlayer(this);

        /// <summary>The weapon the entity currently holds.</summary>
        public string CurrentWeapon =>
            this.GetCurrentWeapon();

        /// <summary>
        /// 64-bit player guid parsed from the hex string the GSC
        /// <c>getguid</c> call returns. Parsed on every access.
        /// </summary>
        public long GUID =>
            long.Parse(this.GetGUID(), NumberStyles.HexNumber);

        /// <summary>Engine classname including the code prefix (raw <c>classname</c> VM field 0).</summary>
        public string Code_Classname
        {
            get => (string)GetField(FieldCodeClassname);
            set => SetField(FieldCodeClassname, value);
        }

        /// <summary>Script-visible classname without the code prefix.</summary>
        public string Classname
        {
            get => (string)GetField(FieldClassname);
            set => SetField(FieldClassname, value);
        }

        public Vector3 Origin
        {
            get => GetField(FieldOrigin).As<Vector3>();
            set => SetField(FieldOrigin, value);
        }

        public string Model
        {
            get => (string)GetField(FieldModel);
            set
            {
                this.SetModel(value);
                SetField(FieldModel, value);
            }
        }

        public int SpawnFlags
        {
            get => (int)GetField(FieldSpawnFlags);
            set => SetField(FieldSpawnFlags, value);
        }

        /// <summary>Entref (as string) of the entity this one points at via the map's target system.</summary>
        public string Target
        {
            get => (string)GetField(FieldTarget);
            set => SetField(FieldTarget, value);
        }

        /// <summary>Targetname this entity is known by in the map.</summary>
        public string TargetName
        {
            get => (string)GetField(FieldTargetName);
            set => SetField(FieldTargetName, value);
        }

        public int Count
        {
            get => (int)GetField(FieldCount);
            set => SetField(FieldCount, value);
        }

        public int Health
        {
            get => (int)GetField(FieldHealth);
            set => SetField(FieldHealth, value);
        }

        public int Dmg
        {
            get => (int)GetField(FieldDmg);
            set => SetField(FieldDmg, value);
        }

        public Vector3 Angles
        {
            get => GetField(FieldAngles).As<Vector3>();
            set => SetField(FieldAngles, value);
        }

        public int BirthTime =>
            (int)GetField(FieldBirthTime);

        /// <summary>Name used by GSC linkTo chains.</summary>
        public string Script_LinkName
        {
            get => (string)GetField(FieldLinkName);
            set => SetField(FieldLinkName, value);
        }

        public Vector3 SlideVelocity
        {
            get => GetField(FieldSlideVelocity).As<Vector3>();
            set => SetField(FieldSlideVelocity, value);
        }

        public string SessionTeam
        {
            get => (string)GetField(FieldSessionTeam);
            set => SetField(FieldSessionTeam, value);
        }

        public string SessionState
        {
            get => (string)GetField(FieldSessionState);
            set => SetField(FieldSessionState, value);
        }

        public int MaxHealth
        {
            get => (int)GetField(FieldMaxHealth);
            set => SetField(FieldMaxHealth, value);
        }

        public int Score
        {
            get => (int)GetField(FieldScore);
            set => SetField(FieldScore, value);
        }

        public int Deaths
        {
            get => (int)GetField(FieldDeaths);
            set => SetField(FieldDeaths, value);
        }

        public string StatusIcon
        {
            get => (string)GetField(FieldStatusIcon);
            set => SetField(FieldStatusIcon, value);
        }

        public string HeadIcon
        {
            get => (string)GetField(FieldHeadIcon);
            set => SetField(FieldHeadIcon, value);
        }

        public string HeadIconTeam
        {
            get => (string)GetField(FieldHeadIconTeam);
            set => SetField(FieldHeadIconTeam, value);
        }

        public int Kills
        {
            get => (int)GetField(FieldKills);
            set => SetField(FieldKills, value);
        }

        public int Assists
        {
            get => (int)GetField(FieldAssists);
            set => SetField(FieldAssists, value);
        }

        /// <summary>Whether the player has radar; stored in the VM as 0/1.</summary>
        public bool HasRadar
        {
            get => (int)GetField(FieldHasRadar) > 0;
            set => SetField(FieldHasRadar, value ? 1 : 0);
        }

        /// <summary>Whether the player's radar is jammed; stored in the VM as 0/1.</summary>
        public bool IsRadarBlocked
        {
            get => (int)GetField(FieldIsRadarBlocked) > 0;
            set => SetField(FieldIsRadarBlocked, value ? 1 : 0);
        }

        /// <summary>Lower 32 bits of <see cref="GUID"/> — the client's user id.</summary>
        public int UserID =>
            (int)(GUID & uint.MaxValue);

        /// <summary>Current network ping in milliseconds.</summary>
        public int Ping =>
            GameInterface.GetPing(EntRef);

        /// <summary>Client's remote endpoint as reported by the engine.</summary>
        public IPEndPoint IP
        {
            get
            {
                // The engine packs ip (high 32 bits) and port (low 32 bits)
                // into one 64-bit value.
                long clientAddress = GameInterface.GetClientAddress(EntRef);
                return new IPEndPoint(new IPAddress(clientAddress >> 32), (int)(clientAddress & uint.MaxValue));
            }
        }

        /// <summary>Hardware id string reported by the client (TeknoMW3-specific).</summary>
        public string HWID =>
            GameInterface.GetEntrefHWID(EntRef);

        /// <summary>
        /// Player name. The getter reads the VM field; the setter writes the
        /// name directly into the client struct's two name buffers (and
        /// null-terminates them), because the VM name field does not feed the
        /// scoreboards. Ignored for non-players and names longer than 15 chars.
        /// </summary>
        public unsafe string Name
        {
            get => (string)GetField(FieldName);
            set
            {
                // Null / over-length names are ignored (the buffers are
                // null-terminated below anyway).
                if (!IsPlayer || string.IsNullOrEmpty(value) || value.Length > MaxNameLength)
                {
                    return;
                }

                WriteAsciiString(ClientAddress(ClientNameOffset1), value);
                WriteAsciiString(ClientAddress(ClientNameOffset2), value);
            }
        }

        /// <summary>
        /// Player clan tag stored in the client struct (max 7 chars). Reads
        /// stop at the first zero byte or the buffer limit.
        /// </summary>
        public unsafe string ClanTag
        {
            get
            {
                if (!IsPlayer)
                {
                    return null;
                }

                return ReadAsciiString(ClientAddress(ClientClanTagOffset), MaxClanTagLength);
            }

            set
            {
                if (!IsPlayer || string.IsNullOrEmpty(value) || value.Length > MaxClanTagLength)
                {
                    return;
                }

                WriteAsciiString(ClientAddress(ClientClanTagOffset), value);
            }
        }

        /// <summary>
        /// Player card title stored in the client struct (max 25 chars). Reads
        /// stop at the first zero byte or the buffer limit.
        /// </summary>
        public unsafe string CardTitle
        {
            get
            {
                if (!IsPlayer)
                {
                    return null;
                }

                return ReadAsciiString(ClientAddress(ClientCardTitleOffset), MaxCardTitleLength);
            }

            set
            {
                if (!IsPlayer || string.IsNullOrEmpty(value) || value.Length > MaxCardTitleLength)
                {
                    return;
                }

                WriteAsciiString(ClientAddress(ClientCardTitleOffset), value);
            }
        }

        /// <summary>Returns the shared wrapper for an entref, creating it on first use.</summary>
        public static Entity GetEntity(int entRef)
        {
            if (!EntityCache.TryGetValue(entRef, out Entity entity))
            {
                entity = new Entity(entRef);
                EntityCache[entRef] = entity;
            }

            return entity;
        }

        /// <summary>True when a script-side string field with this name was set.</summary>
        public bool HasField(string name)
        {
            name = name.ToLowerInvariant();
            return _privateFields.ContainsKey(name);
        }

        /// <summary>
        /// Reads a GSC script field set on this entity from GSC code (the
        /// string-keyed children of the entity's VM variable — "sessionteam",
        /// custom per-map fields, ...). Null when the entity has no script
        /// variable or the field does not exist. Array-valued fields come
        /// back as <see cref="ScriptArray"/>, entities as <see cref="Entity"/>.
        /// </summary>
        public Parameter GetGscField(string name)
        {
            ScriptArray fields = ScriptArray.FromEntity(this);
            if (fields == null)
            {
                return null;
            }

            foreach (Parameter key in fields.Keys)
            {
                if (key != null && key.Type == VariableType.String &&
                    string.Equals(key.As<string>(), name, StringComparison.OrdinalIgnoreCase))
                {
                    return fields[key];
                }
            }

            return null;
        }

        /// <summary>True when the entity has a GSC script field with this name.</summary>
        public bool HasGscField(string name) =>
            GetGscField(name) != null;

        /// <summary>
        /// Reads a script-side string field previously set with
        /// <see cref="SetField(string, Parameter)"/>.
        /// </summary>
        /// <exception cref="KeyNotFoundException">No field with this name was set.</exception>
        public Parameter GetField(string name)
        {
            name = name.ToLowerInvariant();

            if (!_privateFields.TryGetValue(name, out Parameter value))
            {
                throw new KeyNotFoundException($"No script field named '{name}' was set on this entity.");
            }

            return value;
        }

        public void ClearField(string name)
        {
            name = name.ToLowerInvariant();
            _privateFields.Remove(name);
        }

        /// <summary>Sets a script-side string field; names are case-insensitive.</summary>
        public void SetField(string name, Parameter value)
        {
            name = name.ToLowerInvariant();
            _privateFields[name] = value;
        }

        /// <summary>
        /// Writes the value pushed onto the script stack into the engine VM
        /// variable <paramref name="fieldID"/>.
        /// </summary>
        public void SetField(int fieldID, Parameter value)
        {
            // Nothing to push: pushing nothing and then letting Script_SetField
            // consume whatever sits on the stack would write a stale value.
            if (value == null || value.IsNull || value.Type == default)
            {
                return;
            }

            value.PushValue();
            GameInterface.Script_SetField(EntRef, fieldID);
        }

        public T GetField<T>(string name) =>
            GetField(name).As<T>();

        public T GetField<T>(int fieldID) =>
            GetField(fieldID).As<T>();

        /// <summary>
        /// Fires a notify on this entity with the given parameters. Arguments
        /// reach GSC handlers in declaration order even though they travel the
        /// stack right-to-left.
        /// </summary>
        public void Notify(string type, params Parameter[] parameters)
        {
            int pushed = Parameter.PushReversed(parameters);
            GameInterface.Script_NotifyNum(EntRef, type, pushed);
        }

        public override string ToString() =>
            $"[Entity:{EntRef >> 16}:{EntRef & ushort.MaxValue}]";

        public override int GetHashCode() =>
            EntRef;

        public override bool Equals(object obj) =>
            obj is Entity entity && entity.EntRef == EntRef;

        /// <summary>Drops all script-side string fields; used when a player slot is reused.</summary>
        internal void ClearAllFields() =>
            _privateFields.Clear();

        /// <summary>
        /// Reads engine VM variable <paramref name="fieldID"/> off the return
        /// stack. Null when the VM slot is empty or holds an unsupported type.
        /// </summary>
        internal Parameter GetField(int fieldID)
        {
            GameInterface.Script_GetField(EntRef, fieldID);
            object value = Function.ReadReturnValue();
            GameInterface.Script_CleanReturnStack();

            // Null means "no value on the return stack"; anything else is one
            // of the known script types, wrapped by the inferring constructor.
            return value == null ? null : new Parameter(value);
        }

        /// <summary>Base address of this entity's writable client struct field at the given offset.</summary>
        private int ClientAddress(int offset) =>
            (ClientStructSize * EntRef) + offset;

        /// <summary>Reads up to <paramref name="maxLength"/> ASCII bytes, stopping at a zero terminator.</summary>
        private unsafe string ReadAsciiString(int address, int maxLength)
        {
            var buffer = new byte[maxLength];
            int count = 0;

            for (; count < maxLength && *(byte*)(address + count) != 0; count++)
            {
                buffer[count] = *(byte*)(address + count);
            }

            return Encoding.ASCII.GetString(buffer, 0, count);
        }

        /// <summary>Writes ASCII bytes plus a zero terminator into the client struct.</summary>
        private unsafe void WriteAsciiString(int address, string value)
        {
            for (int i = 0; i < value.Length; i++)
            {
                *(byte*)(address + i) = (byte)value[i];
            }

            *(byte*)(address + value.Length) = 0;
        }
    }
}
