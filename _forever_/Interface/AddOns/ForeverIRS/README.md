# Forever IRS: character statistics

A character statistics page for WoW: Forever. One painted window shows your character's life in numbers: creatures killed, quests, deaths, the most gold you ever held, combat records, adventures, PvP, professions, wealth, what you've eaten and drunk, and every final boss you've beaten. Open it for yourself, or for any player you can inspect.

Alliance characters get an Elwynn vista, Horde characters get Durotar. Both have a dusk and a night sky.

## Use it

- `/irs` opens your target's sheet, or your own when nothing is targeted.
- **Me** and **Target** switch whose sheet you're looking at. **Refresh** reads it again.
- **Overview**: four headline numbers, then Combat, Adventure, Player vs. Player, Professions, Wealth, and Consumed & Collected.
- **Dungeons & Raids**: dungeons and raids entered, dungeon deaths, and every dungeon, one row each, with how many times its final boss fell. Dungeons the game doesn't track say so.
- **PvP**: honorable kills, killing blows, battlegrounds and duels, then each battleground (Warsong Gulch, Arathi Basin, Alterac Valley, Darkspear Islands), World PvP and your records.
- **Skills**: professions in depth: every skill, recipes known per profession, fish caught, dailies, disenchanting, bandages.
- **Characters**: every sheet saved on this account, yours and those you've inspected. Click a column to sort, click a name to open the sheet.
- **Compare with me** (off until you turn it on): on someone else's sheet, shows your own numbers beside theirs in blue.
- **Since last time**: on a sheet with an earlier visit saved, green numbers show what changed since then. Your own sheet saves quietly at login and logout, never in combat or inside instances.
- Hover any number for details. **Sky** switches between dusk and night. **With Inspect** chooses whether inspecting someone opens their sheet by itself.

Commands: `/irs me`, `/irs target`, `/irs characters`, `/irs demo` (your numbers under a made-up name and guild, for screenshots; never saved), `/irs compare`, `/irs dusk`, `/irs night`, `/irs auto on|off` (open beside Inspect), `/irs scale 0.6-1.6|reset`, `/irs reset` (window position), `/irs status`.

## Where the numbers come from

The game's own statistics API (the same counters as the Achievements window's Statistics tab), read directly. Every statistic id was checked against the Forever client's Achievement data for build 1.60.1.70888 (live). A counter the game hasn't moved yet shows as 0; one it didn't send shows as a dash.

Sheets are saved only on your computer, in `ForeverIRSDB`, at most 30 per character.

## Licence

MIT. See LICENSE.
