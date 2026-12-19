﻿namespace InfinityScript
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    // HUD element helpers (mostly HudElem extension methods).
    public static partial class GSCFunctions
    {
        public static void ChangeFontScaleOverTime(this HudElem hud, float time)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.moveovertime2, time);
        }

        public static void ClearAllTextAfterHudelem(this HudElem hud)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.clearalltextafterhudelem);
        }

        public static void ClearTargetEnt(this HudElem hud)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.cleartargetent);
        }

        public static void Destroy(this HudElem hud)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.destroy);
        }

        public static void FadeOverTime(this HudElem hud, float time)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.fadeovertime, time);
        }

        public static void FadeOverTime2(this HudElem hud)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.fadeovertime2);
        }

        public static void MoveOverTime(this HudElem hud, float time)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.moveovertime, time);
        }

        public static void MoveOverTime2(this HudElem hud)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.moveovertime2);
        }

        public static HudElem NewClientHudElem(Entity client)
        {
            Function.Call(ScriptNames.FunctionList.newclienthudelem, client);
            return new HudElem(Function.GetReturnsAsEntity());
        }

        public static HudElem NewHudElem()
        {
            Function.Call(ScriptNames.FunctionList.newhudelem);
            return new HudElem(Function.GetReturnsAsEntity());
        }

        public static HudElem NewTeamHudElem(string team)
        {
            Function.Call(ScriptNames.FunctionList.newteamhudelem, team);
            return new HudElem(Function.GetReturnsAsEntity());
        }

        public static void Obituary(Entity victim, Entity attacker, string weapon, string meansOfDeath)
        {
            Function.Call(ScriptNames.FunctionList.obituary, victim, attacker, weapon, meansOfDeath);
        }

        public static void Reset(this HudElem hud)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.reset);
        }

        public static void ScaleOverTime(this HudElem hud, float time, int width, int height)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.scaleovertime, time, width, height);
        }

        public static void SetClock(this HudElem hud, float time, float totalTime, string material, int width = 64, int height = 64)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setclock, time, totalTime, material, width, height);
        }

        public static void SetClockUp(this HudElem hud, float time, float totalTime, string material, int width = 64, int height = 64)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setclockup, time, totalTime, material, width, height);
        }

        public static void SetMapNameString(this HudElem hud, string mapname)
        {
            throw new NotImplementedException();
        }

        public static void SetPlayerNameString(this HudElem hud, Entity player)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setplayernamestring, player);
        }

        public static void SetPulseFX(this HudElem hud, int speed, int decayStart, int decayDuration)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setpulsefx, speed, decayStart, decayDuration);
        }

        public static void SetShader(this HudElem hud, string material, int width = 64, int height = 64)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setshader, material, width, height);
            hud.ShaderI = material;
            hud.Width = width;
            hud.Height = height;
        }

        public static void SetTargetEnt(this HudElem hud, Entity entity)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.settargetent_hud, entity);
        }

        public static void SetTenthsTimer(this HudElem hud, float time)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.settenthstimer, time);
        }

        public static void SetTenthsTimerUp(this HudElem hud, float time)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.settenthstimerup, time);
        }

        public static void SetText(this HudElem hud, string text)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.settext, text);
        }

        public static void SetTimer(this HudElem hud, float time)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.settimer, time);
        }

        public static void SetTimerUp(this HudElem hud, float time)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.settimerup, time);
        }

        public static void SetValue(this HudElem hud, int value)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setvalue, value);
        }

        public static void SetWaypoint(this HudElem hud, bool constantSize)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setwaypoint, constantSize);
        }

        public static void SetWaypoint(this HudElem hud, bool constantSize, bool pinToScreenEdge)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setwaypoint, constantSize, pinToScreenEdge);
        }

        public static void SetWaypoint(this HudElem hud, bool constantSize, bool pinToScreenEdge, bool fadeOutPinnedIcon)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setwaypoint, constantSize, pinToScreenEdge, fadeOutPinnedIcon);
        }

        public static void SetWaypoint(this HudElem hud, bool constantSize, bool pinToScreenEdge, bool fadeOutPinnedIcon, bool is3D)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setwaypoint, constantSize, pinToScreenEdge, fadeOutPinnedIcon, is3D);
        }

        public static void ShowHudSplash(this Entity entity, string splash, int slot)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.showhudsplash, splash, slot);
        }

        public static void ShowHudSplash(this Entity entity, string splash, int slot, int optionalNum)
        {
            Function.SetEntRef(entity.EntRef);
            Function.Call(ScriptNames.FunctionList.showhudsplash, splash, slot, optionalNum);
        }

        public static void SetTimerStatic(this HudElem hud, float time)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.settimerstatic, time);
        }

        public static void SetTenthsTimerStatic(this HudElem hud, float time)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.settenthstimerstatic, time);
        }

        public static void SetWaypointEdgeStyle_RotatingIcon(this HudElem hud)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setwaypointedgestyle_rotatingicon);
        }

        public static void SetWaypointEdgeStyle_SecondaryArrow(this HudElem hud)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setwaypointedgestyle_secondaryarrow);
        }

        public static void SetWaypointIconOffScreenOnly(this HudElem hud)
        {
            Function.SetEntRef(hud.Entity.EntRef);
            Function.Call(ScriptNames.FunctionList.setwaypointiconoffscreenonly);
        }
    }
}
