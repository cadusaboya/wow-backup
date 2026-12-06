# WowSimsExporter

## [v3.2.21](https://github.com/wowsims/exporter/tree/v3.2.21) (2026-12-02)
[Full Changelog](https://github.com/wowsims/exporter/commits/v3.2.21) [Previous Releases](https://github.com/wowsims/exporter/releases)

- Merge pull request #102 from wowsims/feature/gear-sync-companion  
    Forever: Gear Sync support (ExportGear, About tab) and real character names  
- Forever: ExportGear keeps your profession levels when the set only names the professions  
- Forever: real name and realm in exports; ExportGear can export someone else's character  
    - Forever's UnitFullName gives first name and surname, not name and realm: exports said  
      name "Archmage", realm "Naage". Now name "Archmage Naage" and the realm from the GUID/realm name.  
    - ExportGear(items, info): info (name, realm, level, race, faction, talents, professions) replaces  
      your character's fields, so a shared set exports as its owner (level, race, talents, spec).  
    - Env.GetSpecFromTalents finds the spec (and sim page) from a talent string.  
    - Snapshot test ignores line endings (Windows checkouts made every flavor fail).  
- Forever: ExportGear(items) opens the window with your character wearing other gear (nothing equipped), for WoWSims Gear Sync's Export button  
- Forever: About tab with the exporter's version, links (site, GitHub, Discord), commands, credits and Gear Sync  
- Forever: Gear Sync info and its Open button live on a new About tab, not on Main  
- Forever: Gear Sync opens from a small gray text link instead of a big button  
- Forever: remove the WowSims 4.0 beta banner (the beta was reverted)  
- Forever: button to open WoWSims Gear Sync when it's installed, a short note when it isn't  
- Merge pull request #100 from wowsims/revert-94-feature/beta-remove-libparse  
    Revert "Feature/beta remove libparse"  
- Revert "Feature/beta remove libparse"  
- Merge pull request #99 from wowsims/revert-95-feature/beta3  
    Revert "Feature/beta3"  
- Revert "Feature/beta3"  
- Merge pull request #95 from wowsims/feature/beta3  
    Feature/beta3  
- Merge pull request #94 from wowsims/feature/beta-remove-libparse  
    Feature/beta remove libparse  
- Merge pull request #93 from wowsims/feature/remove-libparse  
    Replace LibParse with a built-in JSON encoder  
- Settings page: character pane button and startup message under General; Open WowSims button  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- WowSims 4.0 beta3: settings page, About tab, bank, loot rolls, shopping list, chat links  
    - Settings move to the game's options (Options > AddOns > WowSimsExporter):  
      each feature adds a group of toggles, so every part of WowSims can be  
      turned off. The Settings tab becomes About: version, help, feedback  
      links (GitHub, Discord), commands, credits and a button to the settings.  
    - Bank: while the bank is open, the Upgrades tab, the batch bag export and  
      the Import tab's item matching include bank items. Bank containers are  
      read from whatever the client defines (retail Enum.BagIndex on Forever).  
    - Loot rolls: an upgrade hint ("WowSims: +3.2%") on the roll window and in  
      chat, from the active stat weights, only for items you can need.  
    - Import: a shopping list of missing items, different enchants and missing  
      gems compared with the sim's set; shift-click to link, or copy the list.  
    - Gear Sets: "Link" puts [WowSims: Set Name] in chat. Other WowSims users  
      can click it to get the set (AceComm whisper) in their Import tab.  
    - Minimap button: right-click menu with quick actions.  
    - English, Simplified and Traditional Chinese for all new text.  
    - Tests: bank export with the bank open, and the settings page.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Merge the LibParse removal into beta  
    Brings in main (including v3.2.10's bag export fix) and switches the 4.0  
    features to the built-in encoder: GenerateOutput and Gear Sets now call  
    Env.JSONEncode. Gear Sets used an unset global LibParse, so exporting a  
    gear set errored; this fixes it.  
    Snapshots: same exports, now shown as real JSON.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Replace LibParse with a built-in JSON encoder  
    Core/Json.lua writes the same JSON LibParse did (arrays up to the highest  
    index with null gaps, [] for empty tables, everything else an object), with  
    sorted keys so the output is stable. LibParse is removed from embeds.xml,  
    .pkgmeta and the project; Ace3 stays.  
    Tests now use the real encoder and show exports as pretty-printed JSON, so  
    the snapshots show [] and null where the old stand-in printed {} and sparse  
    keys. tools/test/json.js checks the encoder's edge cases and runs in CI.  
    Encoder and its test from #79.  
    Co-Authored-By: Kayla Glick <kaylaglick12@gmail.com>  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Merge pull request #92 from wowsims/feature/beta-banner  
    Forever: banner in the Export window linking to the WowSims 4.0 beta  
- Forever: banner in the Export window linking to the WowSims 4.0 beta  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Merge main into beta  
- Merge pull request #91 from wowsims/fix/bag-export-quality  
    Forever: fix batch bag export (green quality is Uncommon on the retai…  
- Forever: fix batch bag export (green quality is Uncommon on the retail client)  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Forever: read item IDs from the new item link format (|cnIQ4:|Hitem:...)  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Merge main into beta  
- Forever: export Skyborne as the sim's High Order (Alliance) or Windshaper (Horde) Skyborne  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- README: WowSims for WoW Forever and releases; keep test snapshots LF  
- WowSims 4.0 (beta): from exporter to full WowSims addon for Forever  
    Everything new is Forever-only; Classic Era, SoD, TBC, Wrath, Cata and Mists  
    run the original exporter code unchanged.  
    Export and inspect  
    - Inspect other players (target, Inspect frame button, or right-click a  
      player's portrait) and export their gear, talents and professions.  
    - Forever names as "Firstname Surname"; item links parsed in the newer format.  
    - Export options: include gear/talents/professions; warn about missing  
      enchants and empty sockets.  
    New tabs  
    - Gear Sets: save, equip, compare, export, send all sets to the sim.  
    - Stat Weights: paste the sim's Pawn export; upgrade lines on item tooltips.  
    - Upgrades: bag items that beat your gear (with Equip) and gear missing  
      enchants or gems.  
    - Inspect: target card, export history with Copy / Gear / Talents / Delete,  
      professions from linked trade skills or picked by hand.  
    - Group: ask your group or guild for exports from anywhere (AceComm), see  
      who has WowSims; sharing can be turned off.  
    - Import: paste the sim's JSON or saved data; gear on a 3D model and paper  
      doll, score vs. what you wear, talent comparison, apply talents (via a  
      trainer, never a reset), professions, save as a gear set.  
    - Settings: minimap button, tooltips, export options, replay the tour.  
    Also  
    - Talent viewer for any class with prerequisite lines (trees generated  
      from the Forever sim).  
    - Tutorial: first-open welcome and a tour of every tab (/wowsims tour).  
    - Version check between WowSims users in guild and group (/wowsims version).  
    - English, Simplified and Traditional Chinese strings for everything new.  
    - Solid window background, remembered window size, minimum window sizes,  
      scrollbars on every tab.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01AYgts6ytdN2gtJ6rMvqAnz  
- Merge pull request #82 from chenjonathanzhang-max/feat/startup-message-toggle  
    feat: add option to disable the startup message  
- Merge pull request #84 from chenjonathanzhang-max/feat/zhTW-locale  
    feat: add zhTW (Traditional Chinese) locale  
- Merge pull request #87 from wowsims/fix/forever-sim-links  
    fix: build sim links from each sim's page rules  
- fix: address review on sim links  
    - Restore WowSimsExporter.lua's CRLF line endings, so the diff shows  
      only the CreateWindow change  
    - List Core/SimLink.lua in WowSimsExporter.wowproj  
    - Return the sim path from Character:SetUnit instead of running spec  
      detection a second time in CreateWindow  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- fix: build sim links from each sim's page rules  
    Each flavor hand-wrote a URL fragment per spec, and some had drifted  
    from what the sims serve: TBC Shadow Priest linked tbc/priest/shadow,  
    which tbc-new doesn't have, and Classic Era linked the SoD sim.  
    Env.GetSimPath now builds the path from the naming rule of the codebase  
    each flavor links to (flat, class/spec or class/role) and only returns a  
    page listed in the flavor's simPages, copied from that repo's makefile  
    or ui/specs folders. AddSpec takes an optional role instead of a URL.  
    Also:  
    - Add Env.IS\_CLASSIC\_ERA\_VANILLA; Era links /classic/, SoD /sod/  
    - Detect the specs that have a sim page but weren't detected before  
    - Link the inspected unit's spec, and the spec on the China mirror  
    - Snapshot every registered spec's link and fail on unlisted pages  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- chore: sync Forever talent table with wowsims/forever (#86)  
    Co-authored-by: generalwrex <1731139+generalwrex@users.noreply.github.com>  
- chore: sync Forever talent table with wowsims/forever (#85)  
    Co-authored-by: generalwrex <1731139+generalwrex@users.noreply.github.com>  
- feat: add zhTW (Traditional Chinese) locale  
    Adds a full zhTW translation covering the same keys as zhCN (62 keys,  
    including the two Show Startup Message strings), registered as its own  
    locale file and loaded from the TOC. RegisterLocale only applies it when  
    the client locale is zhTW, so loading it elsewhere is a no-op.  
- feat: add option to disable the startup message  
    Adds a 'Show Startup Message' toggle to the addon options (defaults to  
    enabled, preserving current behavior). When disabled, the initialization  
    message with the command list is no longer printed to chat on login.  
    - New showStartupMessage profile default in SavedDataManager  
    - Options toggle wired with AceConfig (order 3, double width)  
    - Startup print gated behind 'showStartupMessage ~= false'  
    - enUS + zhCN locale entries  
- chore: sync Forever talent table with wowsims/forever (#81)  
    Co-authored-by: generalwrex <1731139+generalwrex@users.noreply.github.com>  
- chore: sync Forever talent table with wowsims/forever (#78)  
    Co-authored-by: generalwrex <1731139+generalwrex@users.noreply.github.com>  
- Merge pull request #71 from dodoels/feat/i18n-zhcn  
    Add localization support (enUS + zhCN)  
- Offer wowsimscn.com next to the international site on zhCN  
    On Forever with a zhCN client, the main tab shows two copyable links:  
    the international sim (wowsims.com/forever) and the China mirror  
    (wowsimscn.com). The mirror only serves its root, so no spec path is  
    appended. Other clients/locales are unchanged.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Add localization support with enUS and zhCN  
    Introduce a lightweight locale system (Locales/Locale.lua) with no new  
    library dependency. All user-facing strings in the UI, options, chat  
    messages and saved-data manager now go through Env.L, keyed by their  
    English text, with a full Simplified Chinese (zhCN) translation.  
    Unsupported-class message now lists localized class names.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Merge pull request #77 from wowsims/feat/forever-talent-marker  
    feat: export the game flavor with each character  
- feat: export the game flavor instead of a talent tree marker  
    Replace the Forever-only "talentTrees" key with "flavor", set by every flavor:  
    era, sod, tbc, wrath, cata, mists or forever. A sim can now tell which client  
    an export came from. The Forever sim uses it to apply talent strings only from  
    Forever exports. The existing "version" key is the addon release, the same on  
    every client, so it can't do this. The sod, tbc, wotlk, cata and mop addon  
    importers read top-level keys one by one, so the new key is ignored there.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- feat: mark Forever talent strings as built from the Forever sim's trees  
    Forever exports now carry "talentTrees": "forever". The Forever sim drops  
    imported talent strings because an Era/SoD export has the same shape but  
    indexes different trees; the marker lets it apply only strings this flavor  
    built from its own tree order. Other flavors don't set the field, so their  
    exports are unchanged.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Merge pull request #76 from wowsims/fix/forever-guards  
    fix: harden Forever talents and version guards found by comparing with forever-beta  
- test: load files like the real client and cover missing Forever talent APIs  
    The snapshot harness now loads a file when the client recognises none of its  
    AllowLoadGameType values, as the game does. The classic clients don't know  
    camelot, so their snapshots load the Forever files and exercise the IS\_FOREVER  
    guard; removing it now fails all six classic snapshots. The Forever snapshot  
    gains exports through C\_ClassTalents and with no talent API at all.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- fix: guard the remaining version-specific files by flavor  
    ClassicTrees.lua, Glyphs.lua and Cata/Reforge.lua relied only on their  
    AllowLoadGameType line. A client that recognises none of the listed game types  
    loads the file anyway, and ClassicTrees.lua calls GetNumTalentTabs on  
    SPELLS\_CHANGED. Return early like the other files under Flavors/.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- fix: keep the Forever export working when talents can't be read  
    GetForeverTalentRanks called C\_SpecializationInfo.GetCombatConfigIDForSpecGroup  
    unguarded. Only the test mock defines it, so on a client without it the spec  
    lookup raised an error and /wse export produced no gear. Read the config through  
    C\_ClassTalents.GetActiveConfigID first, fall back to the spec group lookup, and  
    return nil (empty talents) when neither exists.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Merge pull request #73 from wowsims/feat/wow-forever-support  
    feat: add WoW Forever support  
- Merge pull request #75 from wowsims/refactor/flavor-modules  
    refactor: describe each game version as a registered flavor  
- ci: run the export snapshots before packaging a release  
    A tag pushed on a commit whose export differs from tools/test/snapshots  
    now fails the release job before the packager uploads anything.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- fix: make MoP inspect profession guessing handle gaps and conflicts  
    Inspecting a MoP player with no shared profession data guesses their  
    professions from gear. It had three bugs, all predating this PR:  
    - An empty ring, hand, wrist, legs, back or shoulder slot crashed the  
      inspect export (method call on a nil item).  
    - Jewelcrafting was never detected: the gem check compared the item's  
      whole gem table with gem IDs, and ipairs stopped at the first empty  
      slot. It now checks each gem of every equipped item.  
    - More than two guessed professions called error(), aborting the export.  
      It now returns no professions, since at least one guess is wrong.  
    The snapshot test gains two inspect scenarios: "gaps" (empty head and  
    ring slots, a Jewelcrafting gem; guesses Enchanting and Jewelcrafting)  
    and "conflict" (three guesses; exports none). The existing inspect  
    export is unchanged.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- test: cover MoP's fourth druid specialization  
    The spec matrix only tried specializations 1-3, so the MoP restoration  
    druid entry (spec ID 105) was never checked. On MoP the matrix now tries  
    every specialization a class has; the snapshot gains one DRUID 4 line.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- refactor: drop dead MoP spec checks and the copied slot table  
    - MoP matches specs by specialization ID, so the 34 AddSpec check  
      functions were never called (and the druid ones were misleading).  
      They now pass nil, and AddSpec documents checkFunc as optional.  
    - EquipmentSpec:GetItemInSlot(slotId) looks items up from EquipmentSpec's  
      own layout, replacing the hard-coded slot table copied into  
      Flavors/Mists/Items.lua.  
    Export snapshots are unchanged.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- test: keep the Forever snapshot stable across talent table syncs  
    The fake Forever client hard-coded the first talent ID of each tree,  
    copied from the generated table. When the daily sync regenerated that  
    table, the Forever snapshot would stop matching, and since the sync PR is  
    opened and merged with the workflow token, no Tests run would catch it  
    before the next unrelated PR failed.  
    - snapshots.js reads the first-of-tree IDs from the generated block in  
      Flavors/Forever/Talents.lua and passes them to the mock  
    - The Forever talents workflow runs the snapshot test before it opens and  
      merges the sync PR  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- chore: update the Addon Studio project file for the new layout  
    The .wowproj listed files that no longer exist (UI.lua under  
    ExportStructures, per-version TOCs, Shared.lua, extras.lua, Misc.lua) and  
    missed most of the addon. It now lists the TOC, embeds.xml and every file  
    the TOC loads, in load order, plus the AceComm, AceHook and LibParse  
    libraries embeds.xml loads and folders for the new directories.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- fix: correct Cata restoration and holy spec entries  
    - Restoration shaman was reported as spec "enhancement"  
    - Restoration druid was reported as "balance" and linked to  
      druid/Restoration; the sim's page is druid/restoration  
    - Holy paladin was reported as "protection"  
    Only these three lines of the Cata snapshot change.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- refactor: describe each game version as a registered flavor  
    Each Flavors/<Version>/Flavor.lua now calls Env.RegisterFlavor{...} with  
    everything that differs for that version: sim URL, classes, item fields,  
    extra events, character pane button anchor, inspect support, and hooks for  
    talents, spec detection, glyphs, professions, the bag export filter and  
    per-item extras (runes, reforges, upgrades, tinkers). Shared code reads  
    Env.Flavor instead of checking which client it runs on.  
    - Split Core/Shared.lua into Core/{Flavor,Util,Tooltip,Professions,  
      Items,Spec}.lua, and move version-specific helpers next to their flavor  
      (SoD runes, MoP upgrades/tinkers/profession inference, Forever talents)  
    - Move ExportStructures/Misc.lua into Core/Professions.lua,  
      Talents/ClassicTrees.lua, Talents/Glyphs.lua and Flavors/Mists/Talents.lua  
    - ItemSpec, EquipmentSpec, Character, UI and WowSimsExporter no longer  
      branch on the game version  
    - Document the structure and the snapshot test in the README  
    Export snapshots for all seven game versions are unchanged.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- refactor: move files into Core, Talents and Flavors folders  
    Pure renames, no content changes, so history follows the code:  
    - Shared.lua -> Core/Shared.lua  
    - extras.lua -> Talents/ClassicTrees.lua  
    - Conditional\_<Version>.lua -> Flavors/<Version>/Flavor.lua  
    - CataReforgeDetection.lua -> Flavors/Cata/Reforge.lua  
    The TOC load order is unchanged; export snapshots are unchanged.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- test: snapshot every game version's export against a fake client  
    tools/test/snapshots.js loads the addon's files in TOC order (honouring  
    AllowLoadGameType) into fengari with a fake client per game version  
    (tools/test/wow\_mock.lua), runs login, player export, bag export, MoP  
    inspect and a class x talent tree spec matrix, and compares the result  
    with tools/test/snapshots/<flavor>.txt. Each fake client only defines the  
    APIs that client has. A new Tests workflow runs it on every PR.  
    Moves the Forever talent test into the same tools/test package.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Merge remote-tracking branch 'origin/main' into feat/wow-forever-support  
    # Conflicts:  
    #	WowSimsExporter.toc  
- Merge pull request #74 from wowsims/chore/update-interface-versions  
    chore: add current Era, TBC Anniversary and Titan interface numbers  
- chore: add current Era, TBC Anniversary and Titan interface numbers  
    Live builds per Blizzard's version service: Classic Era 1.15.9 (11509),  
    TBC Anniversary 2.5.6 (20506), Titan Reforged 3.80.2 (38002). Older  
    numbers are kept for clients that haven't updated.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- ci: merge Forever talent syncs and watch client interface numbers  
    - Forever talents workflow merges its own sync PR once the preset test  
      has passed on the regenerated table; releases still need a tag  
    - Add tools/update\_interface\_versions.py and a daily Interface versions  
      workflow: reads each supported flavor's live build from Blizzard's  
      version service and opens a PR (for review) adding new interface  
      numbers to the TOC  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- test: check Forever talent export against wowsims/forever presets  
    - Add tools/forever\_talents\_test: replays every talent string from the  
      sim's spec presets and saved builds, plus a maxed build per class,  
      through Conditional\_Forever.lua under fengari with mocked C\_Traits data  
    - Record the source wowsims/forever commit in the generated table, and  
      leave the file untouched when the table itself hasn't changed  
    - Add a Forever talents workflow: runs the test on PRs, and daily  
      regenerates the table and opens a PR when the sim's trees change  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- fix: address review findings for WoW Forever support  
    - Debounce auto-save so the save runs after the last change event, with  
      up-to-date talent data, instead of dropping events within the throttle  
    - Skip uncached items in the bag export filter instead of erroring on a  
      nil item level  
    - Count talent ranks granted without spending points (currentRank)  
    - Fail the talent generator if a class doesn't have exactly three trees  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- feat: add WoW Forever support  
    WoW Forever runs on the retail client, so the addon did not load there and  
    relied on classic-only APIs. wowsims.com/forever's addon importer already  
    links to this addon and accepts the Classic Era export format.  
    - Detect Forever via WOW\_PROJECT\_CAMELOT and add interface 16001  
    - Add Conditional\_Forever.lua: sim link, classes, spec detection, and a  
      C\_Traits-based talent export in the sim's positional string format  
    - Generate the talent definition ID table from wowsims/forever trees with  
      tools/gen\_forever\_talents.py  
    - Use GetProfessions/GetProfessionInfo and C\_Item fallbacks on Forever  
    - Export random\_suffix items, no glyphs, and register trait events  
    - Skip events the client doesn't know; fall back to Settings.OpenToCategory  
    - Move table.contains and TableMaxValIndex into Shared.lua  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Merge pull request #72 from wowsims/fix/disable-wowi-release  
    ci: disable WoWInterface upload and bump checkout to v4  
- ci: disable WoWInterface upload and bump checkout to v4  
    Every release since v3.2.0 has failed because the WoWInterface upload  
    errors with curl HTTP/2 PROTOCOL\_ERROR (likely a stale WI\_API\_KEY), which  
    makes the packager exit 1 even though CurseForge, Wago and GitHub uploads  
    succeed. Comment out WOWI\_API\_TOKEN until the token is regenerated.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- Merge pull request #69 from timfennis/fix/mop-inspect-button  
    fix: restore MoP inspect button  
- Merge pull request #67 from kwyatt/fix/tbc-sim-links  
    TBC: Fix: include class name in  wowsims.com links  
- fix: restore MoP inspect button  
- fix: include class name in TBC wowsims.com links  
    Env.AddSpec URL suffixes for TBC were missing the class segment, so  
    generated links (e.g. shaman elemental) pointed to  
    wowsims.com/tbc/elemental instead of wowsims.com/tbc/shaman/elemental.  
    Prepend the class to every spec's URL suffix.  
- Merge pull request #66 from MR-Valdez/main  
    fix TBC button location, tied to pvp char tab - THANK YOU!   
- fix TBC button location, tied to pvp char tab  
- new checkbox text was cutoff, fixed width of checkbox  
- put button back to og style and place  
- Added Show Character Pane Button option  
    adjusted placement and size of open button  
    changed open button to be the wowsims icon.  
- Merge pull request #65 from Adal4/main  
    Added category for 5.5.4  
- Added category for 5.5.4  
    The PTR shows us that MoP 5.5.4 will have the same addon categorization system as Retail.  
    Source:  
    https://warcraft.wiki.gg/wiki/TOC\_format#Category  
    https://warcraft.wiki.gg/wiki/Addon\_Categories#Development\_Tools  
- Merge pull request #63 from xeropresence/unusedfix  
    Update CreateEquipmentSpec to exclude version  
- Update CreateEquipmentSpec to exclude version  
    Remove version from EquipmentSpec initialization.  
    It is included in the player details section  
- Merge pull request #61 from wowsims/fix-release  
    Update Wago project ID  
- readded wowinterface  
- changed wago project id and deleted wowinterface release  
- Merge pull request #58 from wowsims/fix-release  
    Fix release action  
- Merge branch 'poly/tbc' into fix-release  
- update release action with the correct token variable name  
- Merge pull request #57 from wowsims/poly/tbc  
    TBC support  
- Update Shared.lua  
- tbc doesnt have glyphs  
- tbc support  
- Merge pull request #56 from Adal4/main  
    TOC unification  
- TOC unification  
- Merge pull request #55 from Poli93/patch-1  
    fix typo  
- typo  
- Merge pull request #52 from Polynomix/korean-locale  
    synapse korean locale  
- more url ref changes  
- changed site url  
- changed synapse parsing for korean locale  
- toc bump  
- Merge pull request #50 from Bezerck/main  
    Add id to export json  
- only call unitguid once  
- Update Character.lua to add Id  
- Merge pull request #1 from wowsims/main  
    merge latest changes  
- Merge pull request #48 from Polynomix/main  
    Infer professions from gear when the target does not have the addon  
- Infer professions from gear when the target does not have the addon  
- Merge pull request #46 from Polynomix/main  
    Fix profession field missing when the inspected target does not have the addon  
- fix profession field missing when the inspected target does not have the addon  
- Merge pull request #45 from Polynomix/main  
    Added missing librairies  
- added missing librairies  
- Merge pull request #41 from Polynomix/main  
    Inspect export  
- clean up  
- Merge remote-tracking branch 'wowsims/main'  
- Merge pull request #43 from Adal4/main  
    Bump interface versions  
- async inspect professions  
- spec detection  
- revert hide bag button  
- Bump interface versions  
- fix separators being 2 characters sometimes  
- Merge pull request #42 from wowsims/kg/era-support  
    Support classic era  
- support classic era  
- Fixed inspecting party and raid members  
- hide export bag button  
- Added button to the inspect frame to export the inspected target  
- Merge pull request #40 from Polynomix/main  
    Fixed a lua error due to some information not being available in the …  
- Fixed a lua error due to some information not being available in the early stage of the game loading  
- Merge pull request #38 from wowsims/profession-names  
    Use C\_TradeSkillUI for localized profession names (Fixes #37)  
- Use C\_TradeSkillUI for localized profession names (Fixes #37)  
- Merge pull request #36 from wowsims/profession-names  
    Use GlobalStrings for localized profession names  
- Use GlobalStrings for localized profession names  
- Merge pull request #34 from wowsims/local-saves  
    add local saves support to be used by external apps  
- add local saves support to be used by external apps  
- Added entry to dropdown menu, remove export bag button  
- Added inspect button on inspected characters frame  
- Merge pull request #32 from Polynomix/inspect  
    inspect export features  
- Thanks to Poly for updating the addon to properly work and load, thank you very much!  
    removed prime from glyph entry for mop  
    adjusted author names for credits, if i missed anyone let me know!  
- Merge pull request #31 from Polynomix/main  
    Updated for MoP classic by Polynomix  
- add pandaren faction detetction  
- pr feedback  
- pr feedback  
- added hand tinker parsing + fix itemSpec field name  
- Update release.yml  
- Merge pull request #29 from wowsims/sod-phase-7  
    Allow getting shoulder "rune" spell  
- Remove version from title since it causes issues with packaging  
- Bump interface  
- Export Soul Engraving spell IDs from shoulder items in bags  
- Add BigWigs packager release folder to gitignore  
