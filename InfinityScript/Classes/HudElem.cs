#pragma warning disable SA1300 // Element should begin with upper-case letter
#pragma warning disable SA1602 // Enumeration items should be documented

namespace InfinityScript
{
    using System;
    using System.Collections.Generic;

    /// <summary>
    /// Server-side HUD element (font strings, icons). Backed by a hidden
    /// entity whose VM fields 0–21 carry the element's state; the property
    /// names below mirror the GSC hudElem fields.
    /// <para>
    /// <see cref="UIParent"/> is the root of the element tree and has no
    /// backing entity (<see cref="Entity"/> is null); reads on it return
    /// defaults instead of throwing.
    /// </para>
    /// </summary>
    public class HudElem
    {
        // ---- Engine VM field ids (hudElem entity contract)
        private const int FieldX = 0;
        private const int FieldY = 1;
        private const int FieldZ = 2;
        private const int FieldFontScale = 3;
        private const int FieldFont = 4;
        private const int FieldAlignX = 5;
        private const int FieldAlignY = 6;
        private const int FieldHorzAlign = 7;
        private const int FieldVertAlign = 8;
        private const int FieldColor = 9;
        private const int FieldAlpha = 10;
        private const int FieldLabel = 11;
        private const int FieldSort = 12;
        private const int FieldForeground = 13;
        private const int FieldLowResBackground = 14;
        private const int FieldHideWhenDead = 15;
        private const int FieldHideWhenInMenu = 16;
        private const int FieldGlowColor = 17;
        private const int FieldGlowAlpha = 18;
        private const int FieldArchived = 19;
        private const int FieldHideIn3rdPerson = 20;
        private const int FieldHideWhenInDemo = 21;

        /// <summary>Shader size used by <see cref="Shader"/> when no explicit size is given.</summary>
        private const int DefaultShaderSize = 64;

        /// <summary>Per-scale-unit font height used when creating font strings.</summary>
        private const double FontUnitHeight = 12.0;

        private static HudElem _uiParent;

        private HudElem _parent;
        private int _xOffset;
        private int _yOffset;
        private string _point;
        private string _relativePoint = string.Empty;

        internal HudElem(Entity entity)
        {
            Entity = entity;
            Children = new List<HudElem>();
        }

        private HudElem()
        {
            Entity = null;
            Children = new List<HudElem>();
        }

        public enum HorzAlignments
        {
            SubLeft,
            Left,
            Center,
            Right,
            Fullscreen,
            NoScale,
            AlignTo640,
            Center_SafeArea,
            Center_Adjustable,
            Left_Adjustable,
            Right_Adjustable,
        }

        public enum VertAlignments
        {
            SubTop,
            Top,
            Middle,
            Bottom,
            Fullscreen,
            NoScale,
            AlignTo640,
            Center_SafeArea,
            Center_Adjustable,
            Top_Adjustable,
            Bottom_Adjustable,
        }

        public enum XAlignments
        {
            Left,
            Center,
            Right,
        }

        public enum YAlignments
        {
            Top,
            Middle,
            Bottom,
        }

        public enum Fonts
        {
            Big,
            Bold,
            ExtraBig,
            HudBig,
            HudSmall,
            Normal,
            Objective,
            Small,
            Default,
        }

        /// <summary>Root element every HUD element is parented to by default.</summary>
        public static HudElem UIParent
        {
            get
            {
                if (_uiParent == null)
                {
                    _uiParent = new HudElem();
                }

                return _uiParent;
            }
        }

        /// <summary>Backing entity; null only for <see cref="UIParent"/>.</summary>
        public Entity Entity { get; set; }

        /// <summary>Horizontal position.</summary>
        public float X
        {
            get
            {
                if (Entity == null)
                {
                    return 0.0f;
                }

                Parameter field = Entity.GetField(FieldX);
                return field != null ? (float)field : 0.0f;
            }

            set => Entity?.SetField(FieldX, value);
        }

        /// <summary>Vertical position.</summary>
        public float Y
        {
            get => GetFloatField(FieldY);
            set => Entity?.SetField(FieldY, value);
        }

        public float Z
        {
            get => GetFloatField(FieldZ);
            set => Entity?.SetField(FieldZ, value);
        }

        public float FontScale
        {
            get => GetFloatField(FieldFontScale);
            set => Entity?.SetField(FieldFontScale, value);
        }

        /// <summary>Font name; values that do not parse read back as <see cref="Fonts.Default"/>.</summary>
        public Fonts Font
        {
            get
            {
                Parameter field = Entity?.GetField(FieldFont);

                if (field == null || !Enum.TryParse((string)field, out Fonts result))
                {
                    return Fonts.Default;
                }

                return result;
            }

            set => Entity?.SetField(FieldFont, value.ToString().ToLowerInvariant());
        }

        public XAlignments AlignX
        {
            get => ParseAlignment(FieldAlignX, XAlignments.Center);
            set => Entity?.SetField(FieldAlignX, value.ToString().ToLowerInvariant());
        }

        public YAlignments AlignY
        {
            get => ParseAlignment(FieldAlignY, YAlignments.Middle);
            set => Entity?.SetField(FieldAlignY, value.ToString().ToLowerInvariant());
        }

        public HorzAlignments HorzAlign
        {
            get => ParseAlignment(FieldHorzAlign, HorzAlignments.NoScale);
            set => Entity?.SetField(FieldHorzAlign, value.ToString().ToLowerInvariant());
        }

        public VertAlignments VertAlign
        {
            get => ParseAlignment(FieldVertAlign, VertAlignments.NoScale);
            set => Entity?.SetField(FieldVertAlign, value.ToString().ToLowerInvariant());
        }

        public float Alpha
        {
            get => GetFloatField(FieldAlpha);
            set => Entity?.SetField(FieldAlpha, value);
        }

        public float GlowAlpha
        {
            get => GetFloatField(FieldGlowAlpha);
            set => Entity?.SetField(FieldGlowAlpha, value);
        }

        public int Sort
        {
            get => GetIntField(FieldSort);
            set => Entity?.SetField(FieldSort, value);
        }

        public bool HideWhenInMenu
        {
            get => GetIntField(FieldHideWhenInMenu) > 0;
            set => Entity?.SetField(FieldHideWhenInMenu, value);
        }

        public bool LowResBackground
        {
            get => GetIntField(FieldLowResBackground) > 0;
            set => Entity?.SetField(FieldLowResBackground, value);
        }

        public bool HideWhenDead
        {
            get => GetIntField(FieldHideWhenDead) > 0;
            set => Entity?.SetField(FieldHideWhenDead, value);
        }

        public bool HideIn3rdPerson
        {
            get => GetIntField(FieldHideIn3rdPerson) > 0;
            set => Entity?.SetField(FieldHideIn3rdPerson, value);
        }

        public bool HideWhenInDemo
        {
            get => GetIntField(FieldHideWhenInDemo) > 0;
            set => Entity?.SetField(FieldHideWhenInDemo, value);
        }

        public bool Archived
        {
            get => GetIntField(FieldArchived) > 0;
            set => Entity?.SetField(FieldArchived, value);
        }

        public bool Foreground
        {
            get => GetIntField(FieldForeground) > 0;
            set => Entity?.SetField(FieldForeground, value);
        }

        public Vector3 Color
        {
            get => Entity == null ? Vector3.Zero : Entity.GetField(FieldColor).As<Vector3>();
            set => Entity?.SetField(FieldColor, value);
        }

        public Vector3 GlowColor
        {
            get => Entity == null ? Vector3.Zero : Entity.GetField(FieldGlowColor).As<Vector3>();
            set => Entity?.SetField(FieldGlowColor, value);
        }

        public string Label
        {
            get => Entity == null ? null : (string)Entity.GetField(FieldLabel);
            set => Entity?.SetField(FieldLabel, value);
        }

        /// <summary>
        /// Client-side only width, used for offset math in
        /// <see cref="SetPoint"/>; the engine never sees this value.
        /// </summary>
        public int Width { get; set; }

        /// <summary>
        /// Client-side only height, used for offset math in
        /// <see cref="SetPoint"/>; the engine never sees this value.
        /// </summary>
        public int Height { get; set; }

        /// <summary>
        /// Parent element. Positioning is relative to the parent's origin;
        /// re-parenting keeps the element registered in the children tree.
        /// </summary>
        public HudElem Parent
        {
            get => _parent;
            set
            {
                _parent?.Children.Remove(this);
                _parent = value;
                value?.Children.Add(this);
            }
        }

        /// <summary>Shader name; setting it also creates a default-sized shader on the element.</summary>
        public string Shader
        {
            get => ShaderI;
            set
            {
                this.SetShader(value, DefaultShaderSize, DefaultShaderSize);
                ShaderI = value;
            }
        }

        public List<HudElem> Children { get; set; }

        internal string ShaderI { get; set; } = string.Empty;

        /// <summary>Creates a per-client font string, parented to <see cref="UIParent"/>.</summary>
        public static HudElem CreateFontString(Entity client, Fonts font, float fontScale)
        {
            HudElem hudElem = GSCFunctions.NewClientHudElem(client);
            hudElem.Font = font;
            hudElem.FontScale = fontScale;
            hudElem.X = 0.0f;
            hudElem.Y = 0.0f;
            hudElem.Height = (int)(FontUnitHeight * fontScale);
            hudElem.Parent = UIParent;

            return hudElem;
        }

        /// <summary>Creates a level-wide font string, parented to <see cref="UIParent"/>.</summary>
        public static HudElem CreateServerFontString(Fonts font, float fontScale)
        {
            HudElem hudElem = GSCFunctions.NewHudElem();
            hudElem.Font = font;
            hudElem.FontScale = fontScale;
            hudElem.X = 0.0f;
            hudElem.Y = 0.0f;
            hudElem.Height = (int)(FontUnitHeight * fontScale);
            hudElem.Parent = UIParent;

            return hudElem;
        }

        /// <summary>Creates a per-client icon (image element).</summary>
        public static HudElem CreateIcon(Entity client, string shader, int width, int height)
        {
            HudElem hud = GSCFunctions.NewClientHudElem(client);
            hud.X = 0.0f;
            hud.Y = 0.0f;
            hud.Width = width;
            hud.Height = height;
            hud.Parent = UIParent;

            if (shader != null)
            {
                hud.SetShader(shader, width, height);
                hud.ShaderI = shader;
            }

            return hud;
        }

        /// <summary>Wraps an existing hudElem entity (as returned by GSC) into a HudElem object.</summary>
        public static HudElem GetHudElem(int entRef) =>
            new HudElem(Entity.GetEntity(entRef));

        public Parameter GetField(string name) => Entity?.GetField(name);

        public Parameter GetField(int index) => Entity?.GetField(index);

        public void SetField(string name, Parameter value) => Entity?.SetField(name, value);

        /// <summary>Positions the element at a matching anchor of its parent, zero offsets.</summary>
        public void SetPoint(string point) => SetPoint(point, point, 0, 0, 0);

        public void SetPoint(string point, string relativePoint) => SetPoint(point, relativePoint, 0, 0, 0);

        public void SetPoint(string point, string relativePoint, int xOffset) => SetPoint(point, relativePoint, xOffset, 0, 0);

        public void SetPoint(string point, string relativePoint, int xOffset, int yOffset) => SetPoint(point, relativePoint, xOffset, yOffset, 0);

        /// <summary>
        /// Anchors this element to <paramref name="point"/> — a combination of
        /// <c>top</c>/<c>bottom</c>/<c>left</c>/<c>right</c>, e.g.
        /// <c>"topright"</c> — of <paramref name="relativePoint"/> on the
        /// parent, shifted by the pixel offsets and animated over
        /// <paramref name="moveTime"/> seconds when positive. Children of this
        /// element are repositioned afterwards.
        /// </summary>
        public void SetPoint(string point, string relativePoint, int xOffset, int yOffset, float moveTime)
        {
            HudElem parent = Parent;
            if (parent == null)
            {
                // elements created outside the factory methods have no parent —
                // anchor them to the level-wide parent instead of NRE-ing.
                parent = UIParent;
                Parent = UIParent;
            }

            point = point.ToLowerInvariant();
            relativePoint = relativePoint.ToLowerInvariant();

            if (moveTime > 0)
            {
                this.MoveOverTime(moveTime);
            }

            _xOffset = xOffset;
            _yOffset = yOffset;
            _point = point;

            ApplyOwnAlignments(point);
            ResolveRelativeAlignments(relativePoint, out HorzAlignments relativeHorz, out VertAlignments relativeVert);

            // A parent without an entity (UIParent) receives the requested
            // alignments directly; otherwise the element inherits the parent's
            // alignment so whole subtrees stay consistent.
            if (parent.Entity == null)
            {
                HorzAlign = relativeHorz;
                VertAlign = relativeVert;
            }
            else
            {
                HorzAlign = parent.HorzAlign;
                VertAlign = parent.VertAlign;
            }

            ComputeHorizontalPlacement(parent, relativeHorz, out int offsetX, out int xFactor);
            ComputeVerticalPlacement(parent, relativeVert, out int offsetY, out int yFactor);

            X = parent.X + (offsetX * xFactor);
            Y = parent.Y + (offsetY * yFactor);

            X += _xOffset;
            Y += _yOffset;

            UpdateChildren();
        }

        /// <summary>
        /// Translates the parent-relative point name into the horizontal and
        /// vertical alignments the element would need against the parent.
        /// </summary>
        private static void ResolveRelativeAlignments(string relativePoint, out HorzAlignments horz, out VertAlignments vert)
        {
            horz = HorzAlignments.Center_Adjustable;
            vert = VertAlignments.Middle;

            if (relativePoint.Contains("top"))
            {
                vert = VertAlignments.Top_Adjustable;
            }
            else if (relativePoint.Contains("bottom"))
            {
                vert = VertAlignments.Bottom_Adjustable;
            }

            if (relativePoint.Contains("left"))
            {
                horz = HorzAlignments.Left_Adjustable;
            }
            else if (relativePoint.Contains("right"))
            {
                horz = HorzAlignments.Right_Adjustable;
            }
        }

        /// <summary>Reads a float VM field, 0 for the parentless element or an empty field.</summary>
        private float GetFloatField(int fieldID) =>
            Entity != null && Entity.GetField(fieldID) is Parameter field ? (float)field : 0.0f;

        /// <summary>Reads an int VM field, 0 for the parentless element or an empty field.</summary>
        private int GetIntField(int fieldID) =>
            Entity != null && Entity.GetField(fieldID) is Parameter field ? (int)field : 0;

        /// <summary>
        /// Reads an alignment field stored as its lowercase enum name.
        /// Unparsable or missing values fall back to <paramref name="fallback"/>.
        /// </summary>
        private T ParseAlignment<T>(int fieldID, T fallback)
            where T : struct
        {
            Parameter field = Entity?.GetField(fieldID);

            if (field == null || !(field.InternalValue is string text) || !Enum.TryParse(text, true, out T result))
            {
                return fallback;
            }

            return result;
        }

        /// <summary>Sets AlignX/AlignY from a point name like <c>"topright"</c>.</summary>
        private void ApplyOwnAlignments(string point)
        {
            AlignX = XAlignments.Center;
            AlignY = YAlignments.Middle;

            if (point.Contains("top"))
            {
                AlignY = YAlignments.Top;
            }
            else if (point.Contains("bottom"))
            {
                AlignY = YAlignments.Bottom;
            }

            if (point.Contains("left"))
            {
                AlignX = XAlignments.Left;
            }
            else if (point.Contains("right"))
            {
                AlignX = XAlignments.Right;
            }
        }

        /// <summary>
        /// Computes the horizontal shift from the parent's left edge to the
        /// requested edge, and its sign. Zero offset means "edges coincide".
        /// </summary>
        private void ComputeHorizontalPlacement(HudElem parent, HorzAlignments relative, out int offset, out int factor)
        {
            // "Left_Adjustable" → "Left": compare the requested edge to the parent's.
            string requestedEdge = relative.ToString().Split('_')[0];

            if (requestedEdge == parent.AlignX.ToString())
            {
                offset = 0;
                factor = 0;
            }
            else if (relative == HorzAlignments.Center || parent.AlignX == XAlignments.Center)
            {
                // One side is centered: meet halfway across the element.
                // (relative == Center is unreachable from SetPoint but kept
                // from the original implementation.)
                offset = (parent.Width == 0) ? 0 : (parent.Width / 2);
                factor = relative == HorzAlignments.Left_Adjustable || parent.AlignX == XAlignments.Right ? -1 : 1;
            }
            else
            {
                offset = parent.Width;
                factor = relative != HorzAlignments.Left_Adjustable ? 1 : -1;
            }
        }

        /// <summary>
        /// Computes the vertical shift from the parent's top edge to the
        /// requested edge, and its sign. Zero offset means "edges coincide".
        /// </summary>
        private void ComputeVerticalPlacement(HudElem parent, VertAlignments relative, out int offset, out int factor)
        {
            string requestedEdge = relative.ToString().Split('_')[0];

            if (requestedEdge == parent.AlignY.ToString())
            {
                offset = 0;
                factor = 0;
            }
            else if (relative == VertAlignments.Middle || parent.AlignY == YAlignments.Middle)
            {
                offset = (parent.Height == 0) ? 0 : (parent.Height / 2);
                factor = relative == VertAlignments.Top_Adjustable || parent.AlignY == YAlignments.Bottom ? -1 : 1;
            }
            else
            {
                offset = parent.Height;
                factor = relative != VertAlignments.Top_Adjustable ? 1 : -1;
            }
        }

        /// <summary>Repositions all children so they follow this element's new anchor.</summary>
        private void UpdateChildren()
        {
            foreach (HudElem child in Children)
            {
                if (child._point == null || child._relativePoint == null)
                {
                    continue; // never positioned — nothing to re-anchor
                }

                child.SetPoint(child._point, child._relativePoint, child._xOffset, child._yOffset);
            }
        }

        /// <summary>
        /// Detaches the element from its parent tree and deletes the engine
        /// entity. Deleting without detaching leaves a dead entref in the
        /// parent's child list, which later repositions the wrong element.
        /// </summary>
        public void Destroy()
        {
            Parent?.Children.Remove(this);
            _parent = null;
            GSCFunctions.Delete(Entity);
            Entity = null;
        }
    }
}
