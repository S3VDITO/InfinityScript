# Example: killstreaks on spawn (custom GSC via the InfinityScript GSC loader)

`dm_killstreaks.gsc` is the stock `maps/mp/gametypes/dm.gsc` **byte-for-byte**
plus a tiny addition: every player receives a free killstreak loadout on spawn
(UAV + Predator Missile + Precision Airstrike, "gimme" - stats untouched).

## Build & deploy

```
gsc-tool.exe -m comp -g iw5 -s pc -w <server>\custom_scripts dm_killstreaks.gsc
python tools\gsc_hook\pack_gsc.py compiled\iw5\dm_killstreaks.gscbin maps\mp\gametypes\dm <server>\custom_scripts
```

Result:
```
<server>\custom_scripts\maps\mp\gametypes\dm        (stack map)
<server>\custom_scripts\maps\mp\gametypes\dm.code   (bytecode)
```

Restart the server. `gsc_hook.log` shows `code patched in place: N bytes`.

## How it works

```gsc
// in main(), after the stock setup:
level thread ks_watch_players();

ks_watch_players()   { level endon("game_ended"); for(;;) { level waittill("connected", player); player thread ks_give_on_spawn(); } }
ks_give_on_spawn()   { self  endon("disconnect"); for(;;) { self  waittill("spawned_player");
                         self maps\mp\killstreaks\_killstreaks::givekillstreak("uav", 0, 0, self); /* ... */ } }
```

`givekillstreak(name, earned, awardxp, owner, nohint)` lives in
`maps/mp/killstreaks/_killstreaks.gsc`; `earned = 0` marks a free "gimme"
streak. Streak names come from `mp/killstreakTable.csv`.

## Lesson learned

Start from the **exact** stock decompile of the script you replace. Replacing
`onstartgametype`/`getspawnpoint`/`onnormaldeath` with stubs breaks spawns,
objectives, grenades (everything lands on origin) - the gametype script wires
those up.
