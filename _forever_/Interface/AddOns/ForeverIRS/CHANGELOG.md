# Changelog

## 0.6.15 — 2026-11-24 — Beta

- New "With Inspect" switch in the window's footer: turn it off and inspecting someone no longer opens their sheet; the Stats button on the Inspect window and /irs still do. Your choice is remembered.

## 0.6.14 — 2026-11-11 — Beta

- /irs demo: your own numbers under a made-up name and guild, for screenshots. Nothing is saved; Refresh picks another name, /irs me goes back.
- Big gains read short ("+79.6k"), and while comparing, numbers of 100,000 and up do too ("1.28m"), so labels keep their room. Hover shows the exact figures.

## 0.6.13 — 2026-11-11 — Beta

- New addon icon: an adventurer's journal.
- Saved text is re-checked when it loads, so it shows as plain words.

## 0.6.12 — 2026-11-11 — Beta

- New Skills tab: professions learned, fish caught, recipes known and weapons maxed up top, then Gathering, Crafting, Recipes known, Fishing, Cooking and First Aid in depth.

## 0.6.11 — 2026-11-11 — Beta

- Hyjal Summit and Barrow Deeps are raids: they sit with Onyxia's Lair under Raids, and Dungeons cleared counts dungeons only.

## 0.6.10 — 2026-11-11 — Beta

- New in Forever lists The Drowned City and Krol'dok Stronghold, which Blizzard's statistics don't track.
- The three dungeon columns end on the same line.

## 0.6.8 — 2026-11-11 — Beta

- Dungeons & Raids lists dungeons, one row each, instead of bosses. Where the game counts several bosses, the row shows the best.
- Dungeons Blizzard's character statistics don't track say "not tracked": Ragefire Chasm, the Stockade and the Wetlands Excavation.
- "Dungeons cleared" replaces "Final bosses".
- Comparing, numbers line up in two columns within every section.

## 0.6.7 — 2026-11-11 — Beta

- Ragefire Chasm is no longer counted: the game's "Bazzalan kills" statistic counts a kind of creature, not Bazzalan, so it showed kills that never happened. Its slot says so.
- Forever's own dungeons always sit together in their column.

## 0.6.6 — 2026-11-11 — Beta

- Battlegrounds in values read WSG, AB, AV and DSI: "WSG (21)".

## 0.6.5 — 2026-11-11 — Beta

- Fix: an inspected player's Played most, Won most, Most HKs in and Most KBs in showed your own values. The game works these out from your own records, so they now show only on your own sheet (hover says why), and old saved sheets drop them.

## 0.6.4 — 2026-11-11 — Beta

- World PvP uses short labels (World HKs, BG HKs, BG deaths, BGs played); hover shows the full name.

## 0.6.3 — 2026-11-11 — Beta

- PvP counts battleground killing blows only: Forever's world and total killing blows include creatures.
- "Killed by players" and "Killed by the other faction" become one row: "Killed by Horde players" on an Alliance sheet, "Killed by Alliance players" on a Horde one.
- Place statistics read "WSG (21)" instead of "21 (Warsong Gulch)".
- World PvP adds battleground honorable kills, deaths in battlegrounds and battlegrounds played.

## 0.6.2 — 2026-11-11 — Beta

- New PvP tab: honorable kills, killing blows, battlegrounds and duels up top, then Warsong Gulch, Arathi Basin, Alterac Valley, Darkspear Islands, World PvP and Records (your most played and most won battlegrounds).
- Full Forever names in the header (first name and surname). The surname no longer shows where a realm would go, and saved sheets are fixed up.
- Dungeons & Raids lists dungeons by name (Hall of Thanes, Shaper's Terrace...), adding the boss where a dungeon has several, and its counts line up in columns, also when comparing.
- Compare with me is off until you turn it on.
- The headline tiles lose their divider lines.

## 0.6.1 — 2026-11-11 — Beta

- The header's painting darkens softly behind your name instead of under a dark box.
- Counters Forever doesn't track (damage and healing done, largest hits) show a dash instead of 0.
- Quests completed shows how many you abandoned; Forever's quests-per-day figure was the total.

## 0.6.0 — 2026-11-11 — Beta

- Forever IRS is now a character statistics page. The gold ledger, assessment and disclaimers are gone.
- A new painted window, with an Elwynn vista for the Alliance and Durotar for the Horde, each in dusk and night.
- Overview: four headline numbers, then Combat, Adventure, Player vs. Player, Professions with skill bars, Wealth, and Consumed & Collected, plus a line of fun facts.
- Dungeons & Raids: entries, dungeon deaths and every final boss the game counts, including Forever's new ones.
- Characters: every saved sheet, sortable; click one to open it.
- Compare with me: your own numbers beside another player's.
- Since last time: green gains since your previous visit. Your own sheet saves at login and logout.
- Smooth motion: the window rises in, numbers count up, bars fill, the tab underline glides.
- Reads 94 statistics, all checked against Forever build 1.60.1.70888. Saved sheets from earlier versions carry over.

## 0.5.7 — 2026-10-11 — Beta

- Clarify that a difference does not prove gold buying and matching totals do not rule it out.
- Explain that reported counters may be incomplete, inaccurate or outdated and cannot trace the original source of transferred gold. Show the same context in related tooltips and copied reports.

## 0.5.6 — 2026-10-11 — Beta

- Recognize Forever build 1.60.1.70338 after checking all 36 statistic definitions, clearing the build-mismatch warning for this client.
- Add “Use your best judgment.” after the gifts, trades, ports and summons explanation, including in related tooltips and copied reports.

## 0.5.5 — 2026-10-09 — Beta

- Replace gameplay judgments with a factual summary of recorded activity and neutral gold comparisons.
- Emphasize that a difference does not necessarily indicate wrongdoing. Clarify that the income breakdown does not itemize gifts, transfers, or player trades such as item sales, ports and summons.
- Hide the statistics-check panel during normal use; show a red error when a request fails or no statistics can be read.
- Improve disclaimer readability and keep the same context in tooltips and copied reports.
- Fix a saved-history loading error caused by timestamps stored as text, while preserving valid observations.

## 0.5.4 — 2026-10-09 — Beta

- Added an automatic statistics check showing whether a capture succeeded and how many counters were readable.
- Show changes since a comparable earlier capture, and clearly distinguish saved snapshots, partial results and failed requests.
- Added clearer data-source and accuracy warnings on the page, in tooltips and in copied reports. A successful fetch does not prove the figures are correct or establish innocence or wrongdoing.
- Checked all 36 statistic definitions against client build 1.60.1.70291 and retained recognition of the previously checked 1.60.1.70124 build.

## 0.5.3 — 2026-10-05 — Beta

- Fix Target getting stuck empty after switching from My character: a visible countdown now leads to an automatic inspection when the cooldown ends.
- Give the income coverage bar a WoW-style border, dark background, threshold colors, and a larger label that fits without clipping.
- Warn beneath active-play assessments when peak gold exceeds recorded income, noting that transfers or incomplete counters may explain the gap.
- Keep manually opened IRS inspections open when Inspect closes, and close old copied reports when switching characters.
- Move the Inspect window's IRS button closer to its frame.

## 0.5.2 — 2026-10-01 — Beta

- Fix the Blizzard achievement UI error `GetCategoryNumAchievements(categoryID, includeSuperceded)` that could occur when an IRS inspection result reached the hidden comparison panel on the Summary page.
- Keep the native comparison panel subscribed to inspection results only while visible. Its event handler and normal comparison behavior are preserved.
- Cover delayed replies, closing/reopening the native panel, lazy loading, and shared-request ownership with regression tests.
- Preserve existing saved history and the accuracy disclaimer.

## 0.5.1 — 2026-10-01 — Beta

- Refresh the CurseForge release package with the current native WoW interface, Activity tab, and sortable character history introduced in prior releases.
- Keep the same gameplay behavior and saved-history format as 0.5.0.
- Retain the MIT license and accuracy disclaimer; exclude personal records, development files, and image metadata from the upload.

## 0.5.0 — 2026-09-30 — Beta

- Add a portrait version of the crest that fits inside the round frame: the emblem and IRS letters, scaled into the visible circle, without the small banner text. The addon-list icon is unchanged.
- Rebuild the window from the game's own templates so it matches Forever's Inspect window: metal frame, crest portrait, title bar and close button, red panel buttons, and the standard inset.
- Switch between **Ledger**, **Activity**, **History** and **Characters** with tabs along the bottom edge. Inspection actions sit at the bottom left; Copy report and Save snapshot at the bottom right.
- Show gold with the game's coin icons and leave out empty denominations, so 90 copper reads as 90c instead of 0g 0s 90c.
- Show counters the game did not report as a grey `--`, like the built-in Statistics view, instead of repeating "Not reported". Hover any figure for its source or the reason it is missing.
- Color character names by class, show the guild as `<Guild>`, and show capture age in minutes, hours, or days.
- Lay out statistics as striped lists under section headings. Shorter labels in the Ledger tab; full names in Activity and tooltips.
- The directory uses the game's search box, Who-list column headers with a sort arrow, and row highlights. It no longer leaves a gap in the button row.
- Draw the window at 120% by default so its text is larger and smoother. `/irs scale 0.6`–`1.6` changes it and `/irs scale reset` restores the default; the window still shrinks to fit small screens. The layout is 690 × 480 before scaling.
- Move **Peak above recorded income** under the gameplay assessment so it shows on the Ledger, Activity and History tabs, with its bar and the share of peak covered by recorded income. Hover it for how to read it.

## 0.4.0 — 2026-09-30 — Beta

- Add an Activity view for all profession ranks and gameplay counters.
- Read five more verified Forever statistics: items disenchanted, resulting materials, fish caught, flight paths taken, and honorable kills.
- Show an explained gameplay assessment with counter coverage, hover evidence, and rules in copied reports. It describes active play or specialization without claiming to detect bots or misconduct. Missing values and gold totals never count against a character.
- Parse correctly grouped integer counters such as 1,234 so large activity totals remain usable.
- Keep the peak-income gap in Activity, preserve old capture times, and protect the expanded saved history from older addon versions.
- No new background scanning, messaging, or external data transfer.

## 0.3.0 — 2026-09-30 — Beta

- Replace the ledger icon with an IRS-inspired fantasy crest featuring a dwarven hammer and an Ironforge gold coin.
- Add **All characters** and `/irs history` / `/irs list`: browse every retained character without a new inspection request.
- Sort by peak gold, total acquired, name, level, last seen, or saved-capture count. Highest peak gold is the default; click a heading to reverse and retain your chosen order across reloads.
- Search by name, realm, guild, or class, with paginated results and access to each saved ledger and its snapshot history.
- Keep missing figures last in either direction and use only the latest saved capture for each row.
- Preserve capture times when browsing. Refreshing a saved character requires that same character to be selected or yourself when applicable.
- Remove the 50-character eviction limit while retaining the latest 20 snapshots per character. Previously evicted records cannot be restored by the update.

## 0.2.0 — 2026-09-30 — Beta

- Add an accuracy disclaimer to the ledger, copied reports, and documentation: figures can be inaccurate, incomplete, or out of date and are not proof of wealth or misconduct.
- Convert WoW's recognized gold/silver/copper icon text into exact copper values, fixing unavailable peak-gap calculations and history changes.
- Upgrade existing saved coin-formatted snapshots without changing their observation times.
- Distinguish counters WoW did not report from actual zeros; hover statistic rows for an explanation.
- Keep an active inspection alive when Refresh is clicked again.
- Prevent missing self-statistics APIs from falling through to another player's values; retain your own wallet even when counters are unavailable.
- Validate saved preferences and history, preserve newer save formats, and enforce history limits on load.
- Fit the ledger and copy-report window to smaller screens and UI scale changes.
- Verify all 31 statistic IDs and labels against client data 1.60.1.70124.
- Add original project artwork, MIT License, installation documentation, and a repeatable release package.

## 0.1.0 — 2026-09-29 — Local preview

- Initial character ledger, self/target statistics, manual copy report, Inspect integration, and bounded local snapshot history.
