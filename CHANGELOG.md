# Changelog

## v1.3.6

- Works with BetterSpire2 1.83.16 (released 2026-12-30). With it, the speed-up of BetterSpire2's incoming damage preview, which is recalculated several times a second during fights, turned itself off (the preview was simply slower with huge decks, never wrong). It is back on. If you don't use BetterSpire2, nothing changes.
- Every player needs v1.3.6 to play together, as with every update.

## v1.3.5

- Co-op: the mod no longer adds "+exactsnap" to its version number, and players no longer need its "Co-op state check" option set the same way to join each other. With another mod that changes the same part of the game (RitsuLib 0.6.28 for example), some players saw their own version listed as different and couldn't tell why. Now the host's setting is used for everyone during the game, automatically; your own settings aren't changed.
- If one player's game can't use the fast state check (its mods loaded in another order, for example), everyone uses the normal one for that game instead of being refused.
- When the mod is turned off for a player, its version now reads "v1.3.5 (mod off)" instead of "v1.3.5+off". Every player must still have it on, or every player off.
- Every player needs v1.3.5 to play together, as with every update.

## v1.3.4

- Works with BetterSpire2 1.83.15 (released 2026-12-29). With it, the speed-up of BetterSpire2's incoming damage preview, which is recalculated several times a second during fights, would otherwise have turned itself off (the preview was simply slower with huge decks, never wrong). If you don't use BetterSpire2, nothing changes.

## v1.3.3

- Supports the game's new beta, v0.115: every speed-up works there as on the public version (v0.111). Without this update, the card tracking that removes the long first-turn freezes of huge decks, the fast creature tooltips, two of the skipped game checks, and parts of the merged relic flashes and of the limited stream of flying cards would have turned themselves off on v0.115 (the game was simply slower, never wrong).

## v1.3.2

- Works with Limitless 1.2.2 (released 2026-11-28). With it, the speed-ups for stacked enchantments (skipping the cards that don't react to an effect, and skipping needless recalculations) would otherwise have turned themselves off. Limitless 1.2.2 changes the campfire's Clone option with stacked enchantments, and this mod leaves that part to the normal game.

## v1.3.1

- Supports the game's new beta, v0.114: every speed-up works there as on the public version (v0.111).
- On the beta, Wah Symphony's number on its card follows the game's new rule (it now counts Cho and Ki cards only).
- The merged relic flashes and the limited stream of flying cards no longer turn themselves off when a game update only rearranges the game's display code without changing what it does: v0.114 did exactly that, and they would have stayed on.
- On the beta, two other mods have problems of their own with v0.114, not caused by this mod: Limitless 1.2.1 (a combat gets stuck when a card is upgraded, and the campfire's Clone option no longer appears with stacked enchantments) and RitsuLib (it refuses to load). Until they update, this mod runs the normal game for the parts RitsuLib touched.

## v1.3.0

- Faster run saves and loads with a huge deck, through a new option, "Faster run saves and loads" (on by default):
  - On the game's beta (v0.113), the game re-read and re-checked the previous save before every backup, about 60-90 ms per save at 10,000 cards. The map travel to a shop went from a worst frame of about 170 ms to about 80 ms in my tests.
  - On both game versions, the main menu (which reads the run save when it opens, up to three times with BaseLib) and Continue no longer spend about 45 ms per read turning the 10 MB save into text the slow way.
- A reshuffle of a whole 10,000-card deck freezes the game about 100 ms less (the worst frame went from about 265-285 ms to about 140-185 ms in my tests, and more in co-op).
- The first turn of a huge-deck combat is faster next to RitsuLib and other mods that rewrite the game's turn start: the speed-up there used to be left off with such mods (about 4 seconds less on the first turn at 10,300 cards in my tests).
- The card sort before a reshuffle or combat start (game beta v0.113) is a bit faster with a huge deck (about 9-18 ms a sort at 10,000 cards instead of 12-22), and sorting the deck view by cost or title is faster.
- More of the speed-up stays on next to other Workshop mods: SynergyMod keeps most of it (its conflicts went from 46 to 19 in my tests); YutaMod, Infinite Upgrades, GensokyoSpire, newsanguo and BetterExperience keep more of it; creature tooltips stay fast next to HonkaiLib, TH_Patchouli and St2bs (the tooltips those mods add still show). The settings page and `bdopt why` no longer list conflicts the mod doesn't actually take.
- Squeeze, Perfected Strike and Crescent Spear damage is now always counted by the game itself; the mod only keeps the count for the numbers shown on the cards. On the beta, Wah Symphony's number on its cards is fast too. Mods that recompute those numbers outside the cards (BetterSpire2's teammate hand panel, SpeedX's damage preview) get the game's normal count.
- Sturdier next to other mods: when another mod's patch fails to apply or is removed in a way that undoes part of this mod's work, the related speed-up now turns itself off reliably, and a few rare error paths fall back to the game's normal behaviour.

## v1.2.0

- Co-op: when the game refuses to let you join only because of this mod (it is on for one player and off for the other, its "Co-op state check" option is set differently next to mods like RitsuLib, or the versions differ), the "mods don't match" message the joining player gets now says which in plain words, in your language, and what to change, instead of listing this mod twice as if it were two different mods. It also says what every player must have the same (the mod on or off, its version, that option next to such mods), and that its other settings may differ.
- Faster relic effects next to Unlimited: No Player Limit and RitsuLib: their changes to the game's save code no longer stop the mod from merging repeated relic flashes (that code only runs when the game starts, never during a flash).
- The settings page's line about other mods now just names them, each once, without a number after each one (`bdopt why` still gives the details).
- More of the speed-up stays on next to other Workshop mods: character and content mods whose changes only concern their own cards, relics or powers (including mods built in debug mode, and mods whose changes depend on their own settings) no longer turn off the skipping of cards that don't react or the damage speed-up, and mods that only log errors from the game's effects no longer turn that skipping off either.
- Mods that add their own effects after (or before) the game's checks of card costs, keywords, playability or damage no longer turn off the speed-up of those checks.
- Big decks keep their fast card tracking and their steady stream of flying cards next to more mods: mods that redirect cards between piles, mark some monsters as secondary enemies, react to only some piles, or only read a creature's state; on the game's beta, the card sort before a reshuffle stays fast next to mods that change only some cards' values; and the check after each action stays fast next to mods that guard the game's combat lists against empty entries.
- With Limitless, stacked enchantments are no longer rebuilt at each combat start for the cards other content mods don't touch (next to mods that change how cards are built or upgraded, they are rebuilt as before). Next to mods that carry their own copy of BaseLib's saved-field code, relics (and with Limitless, cards and stacked enchantments) are no longer saved the slow way.
- Relic flashes at a big campfire clone are merged again next to mods whose change to the game's save code only runs once.
- The main menu no longer freezes for a moment right after it shows: the mod's start-up work is now partly done in the background while the game loads, and the rest is spread over the menu's first frames (its longest frame went from about 110-145 ms to about 25-35 ms in my tests).
- On the game's beta (v0.113), a huge deck's combat start is much faster next to library mods like RitsuLib: the game's card sorting no longer redoes the same work for every card (with about 10,000 cards, a combat start went from about 3 minutes 15 seconds to under 50 seconds in my tests, and each sort before a reshuffle is as much faster). Without such mods it went from 10 to 5 seconds. The cards' order is unchanged.
- Playing a card is faster with a huge deck of stacked enchantments next to such mods, on both game versions: with about 10,000 cards, a card play went from 7-10 seconds to 3.5-5.5.

## v1.1.0

- Faster alongside RitsuLib and the mods built on it: most of the game's effects (cards played, drawn or moved, energy, damage...) keep the mod's speed-up next to them instead of falling back to the normal game, and big reshuffles keep their steady stream of flying cards.
- The settings page (hover the flying cards option) and `bdopt why` now say when another mod's changes to the look or sound of flying cards are left out for the cards that don't fly.
- More of the speed-up kept next to mods that change the game's effects themselves (EnchantLib, KitLib, Zone, Downfall, PengoTarot...), and relic flashes still merged next to mods that change the game's sounds (ARAM, RegentFX...), each of their sounds still played.
- Relic flashes are merged again next to BaseLib, Limitless and mods that change how relics or their flashes look (RitsuLib, ARAM, skin mods...): a relic flashing thousands of times at once (Bing Bong at a campfire) no longer risks a black screen there. Only the look of the merged flashes is affected, each sound still plays, and the settings page (hover "Merge repeated relic flashes") and `bdopt why` name those mods.
- Creature tooltips stay fast next to mods that change the tooltip panel (Minty, RitsuLib, Downfall, Zone...): while the mouse is on a creature in a huge-deck combat, its tooltips are no longer rebuilt after every action when they haven't changed. What those mods add to the panel is kept as it was until the tooltips change; the settings page (hover "Creature hover tips") and `bdopt why` name them.
- On the game's beta (v0.113), the card sort before each reshuffle stays fast next to mods that change card costs (RitsuLib and the mods built on it, PengoTarot...): with a huge deck the combat start and reshuffles no longer freeze for minutes there. Their cost changes still apply to every card; the settings page (hover "Card pile lookup") and `bdopt why` name those mods.
- Faster attacks and damage previews next to Downfall and Watcher: their change to the game's damage calculation is now recognized as leaving it untouched for the cards, relics and powers it doesn't concern, so the mod keeps skipping those; `bdopt why` and the settings page (hover "Skip non-reacting cards") say so.
- Faster screen refreshes after each action next to mods that add to the game's lists of what reacts to effects (RitsuLib and the mods built on it, EnchantLib, Zone the Spire): their additions, and which of them each check needs, are worked out once per refresh instead of once per check, including when a mod also reacts to those refreshes itself (RitsuLib does), so playing cards is faster next to RitsuLib. Such a mod's own reaction never gets those reused additions: they are worked out again for it. The game's own values are never affected; `bdopt why` and the settings page (hover "Combat refresh") name those mods.
- Faster state check after each action next to those same mods (RitsuLib and the mods built on it, EnchantLib, Zone the Spire), in co-op and, on the game's newer versions, in solo: with a huge deck their additions are worked out once per check instead of for every card, then compared with the game's own before the check is used, and a check where they ever differ is built again the normal way. With about 10,000 cards and RitsuLib on the game's public version, a card play went from about 34 seconds to 7 in my tests, and the combat start from about a minute to half a minute. In co-op next to such mods, a player whose state check can't do this ("Co-op state check" off) can't join a game with players whose check does, and the other way round (the game says the mods don't match; this mod's version then ends in "+exactsnap"). `bdopt why` and the settings page (hover "Co-op state check") name those mods.
- Safer next to other mods: a few more of their changes are now noticed where the mod skips work for cards that don't react or merges a relic's repeated flashes (it then leaves that part to the normal game, or plays each flash's sound as the game would), and `bdopt why` no longer reports a false conflict for some saved fields other mods add to runs.
- Fixed: next to a mod that changes some of the game's code only after the game has started, part of this mod could keep using the game's old code there, without that mod's change. It now picks the change up at the end of the frame, or leaves that part to the normal game when it can't.
- Co-op: every player must now have the mod on, or every player off: a player with it off can't join a game where it's on, and the other way round (the game says the mods don't match). In a co-op game (a run, its lobby, or the lobby of a saved co-op run), turning the whole mod off or on with `bdopt` shows a warning and only happens after `bdopt off yes` or `bdopt on yes`. With the mod off while the others have it on, your combats would start much later than theirs, and the game could then lose their actions; the same the other way round. After such a switch, a player who disconnects can only rejoin once every player has the same setting again. A game started with the mod off takes part in this check too.
- The settings menu's minimum-relics slider for the fast combat start is now greyed out, with the reason on hover, whenever the fast combat start can't run.
- Fixed: a creature's tooltip could stay on screen over an open potion menu when the combat changed in co-op.
- On the game's beta (v0.113), using `bdopt` no longer marks your run as one where a debug command was used.
- With the mod turned off, the mods screen no longer shows its image (as when the game starts with the mod off).
- Errors from the game or other mods in code this mod touches now keep their full details in the log, which makes bug reports easier to trace.
- Safer with Limitless: a safety check on its stacked enchantments that only ran in test builds now runs for everyone, and turns that part off if it ever finds a difference.
- The "Co-op state check" description now says it also speeds up solo games on the game's newer versions (the public v0.111 and the beta).
- The settings and the `bdopt` command now show, from the main menu, which other mods keep part of the optimizations off, and why (`bdopt why`).
- In the settings menu, an optimization's name is now orange when part of it runs the normal game here (another mod changes what it speeds up, or part of it turned itself off), and red when it is switched on but none of it can run; hover it to see why. Other mods are named as on the game's mods screen, each mod once (a mod made of several parts no longer shows up several times under technical names).
- Safer with other mods and future game updates: more of the game and mod code the optimizations rely on is checked, and a change there leaves only that part to the game.
- Works alongside mods that redirect how other mods find the game's code (CrossVersionCompat): the mod now finds the game's code itself, so none of its optimizations is wrongly left to the game there, and other mods keep their names in its messages. If such a mod loads a modified copy of this mod, this mod stays inactive for that session (the co-op check aside) and its settings say why.
- Safer with mods that add or remove their changes while you play: the mod notices at once, steps aside where needed, and turns a part off if another mod's change ever leaves it not running.
- Fixed: with a mod that restarts or reloads a combat while it starts (quick restart, quick load), the game's animations could stay instant until the next combat.
- With a mod that reloads a co-op run or brings everyone back to the lobby, `bdopt off` and `bdopt on` still ask for confirmation.
- When a player has the mod off, the "mods don't match" message (and mod sync tools) now show this mod with a version ending in "+off", instead of an unknown mod.
- Smoother with mods that preview cards (Random Foreseer): their previews no longer make the mod rebuild its lists.
- Works better alongside big mod packs (RitsuLib, Spire Synergies, Zone the Spire, Ascended Expansion...): when another mod only adds its own effects around the game code the mod speeds up, or only reacts to its own cards and relics, that optimization now keeps running instead of falling back to the normal game. Other changes still leave that part to the game, as before.
- Works better alongside mod libraries and content mods that add their own effect sources to the game's lists (RitsuLib and the mods built on it, multi-enchantment mods), give cards their own extra hand or card piles (RitsuLib), adjust a value before the game computes it (ARAM: Mayhem's shop prices) or only read what the game computed (Who Carried?): the checksum, screen refresh and card-location optimizations keep running there instead of falling back to the normal game.
- The settings page and `bdopt why` now show the effect-list filter as not running when another mod changes the game's effect lists (it was shown as working while it waited), and name the cards or relics of other mods that keep the beta's shuffle sort on the normal game.
- The check of which other mods keep part of the optimizations off now runs during the game's loading where it can, and opening the settings (or `bdopt`) right after the main menu appears finishes it first, so they never show an incomplete list.

## v1.0.3

- On the game's current beta (v0.113): reshuffling a big draw pile and starting a combat with Stone Cracker no longer freeze the game for seconds (with four players and big decks, that freeze could disconnect a player), and every game effect is now optimized (four of its new ones were still left to the game).
- Fixed: an enemy's hover tip panel could stay where it was when the enemy moved or changed size while keeping the same tips (when a summon lays the enemies out again, for example).
- Fixed: if the mod's settings page ever failed to load (after a BaseLib update, for example) while the mod was saved as turned off, it stayed off at every start with no way to turn it back on.
- Fixed: a finished run's data stayed in memory until the next run's first shuffle.
- Turning the mod off now really gives every idle button its normal input back (some still waited for a click).
- Safer with other mods and future game updates: the mod now notices more ways another mod or a game update can change the code it relies on (how cards are copied and saved, Limitless's stacked enchantments, the cards that count others in your piles), and then leaves only that part to the game.

## v1.0.2

- Works with the game's current beta (v0.113): its new run and dominion effects are handled, and the optimizations stay on there. The same version still works on the public game.
- Checked with BaseLib 3.4.8 and Limitless 1.2.1. With BaseLib 3.4.8, block calculations and its healing effects stay optimized.
- Fixed rare cases that could have desynced a co-op game: turning on 'Limitless enchantment copies' during a combat, a content mod storing its own values on cards, or another mod changing how cards are saved. Safety checks meant to detect that last case never actually ran; they do now.
- Turning the mod off now gives idle buttons their normal input right away (before, only after a click).
- Better compatibility: the mod steps aside in more places when another mod changes the same game code, including some visual effects (hover tips, relic flashes, cards flying to their pile).

## v1.0.1

- Fixed: with Limitless, opening a player's profile in co-op could leave the back button stuck, with no way back to the map. At startup this mod could accidentally undo another mod's changes to a few game screens (here BaseLib's, which Limitless's relic bar needs). It no longer can, and if something ever goes wrong there it now puts the other mod's changes back.

## v1.0.0

- Version 1.0: the goal set for this mod is reached. In my tests with two players at 11,000 cards each and 189 relics, waiting, hovering, playing cards with the mouse and ending the turn all stay above 120 fps almost all the time. Starting a combat is a single pause of about half a second (your numbers will differ on another PC).
- The mod's version now shows at the top right of its settings page: every co-op player needs the same one.
- A game or mod update now turns off only the part of an optimization it really touches. If part of one stops working, its settings tooltip and `bdopt` say so.
- Better compatibility: the mod steps aside for more of the game's code when another mod changes it.
- 'Instant combat animations' can no longer freeze the game on a screen that waits for its own animations (the same kind of freeze v0.12.1 fixed).

## v0.12.1

- Fixed a crash: after quitting once a fight was won and continuing the run, a screen previewing a card transformation before the next fight (Aroma of Chaos, for example) froze the game, then crashed it.
- Fixed: after continuing a run that way, waits outside combat (rest sites, events) were skipped until the next fight.
- Turning off "Effect listener lists" now turns all of it off, and turning off "Memory cleanups at quiet moments" during a fight fully restores the normal memory settings.
- Better safety nets: if the co-op state check ever finds a difference, every part of it now turns off at once, and the Squeeze, Perfected Strike and Crescent Spear counts go back to the game's own after an error.

## v0.12.0

- Co-op runs no longer get heavier with every combat: the game kept a full copy of every other player's deck in memory at each combat, for the rest of the run, and this mod kept a finished combat's cards until the next one. In my tests with two players at 10,300 cards each, memory after 8 combats is about 530 MB instead of 1.3 GB, and the longest freeze when starting the 8th combat is about 0.6 s instead of 2 s. The more players, the bigger the difference.
- Combat start with Limitless is much shorter, from the first combat of a session and for every player's deck: in my tests with two players at 10,300 cards each, the longest freeze is about 0.5 s instead of 0.9 s. Solo with 10,300 cards, no room took longer than about 0.3 s to enter over a whole run.
- Shorter memory cleanups at every deck size: the game's animated texts create much less temporary data. In my tests on the map, they take about 0.01 s instead of 0.02 to 0.03 s, and a third of the time overall.
- Squeeze, Perfected Strike and Crescent Spear no longer count your whole deck each time their value is shown.
- Now tested with four players: 10,300 cards each (41,000 in one combat) with no desync, and about 320 fps while nothing happens on the PC used for the tests.
- Better protection against game updates: two more optimizations now turn themselves off if the game code they rely on changes.

## v0.11.0

- Shorter freezes everywhere, even with a small deck: the game's animated texts now free their temporary memory right away. In my tests on the map, the memory cleanups take about 0.02 to 0.03 s instead of 0.07 to 0.09 s, and the slowest frame went from about 85 ms to 29 ms (your numbers will differ on another PC).
- Co-op with huge decks: the state check after each action is much shorter when a card changes cards in your draw pile, or while a cost effect is active (Curious, Corruption, Spiked Gauntlets...). In my tests with 11,000 cards per player, it re-read the whole draw pile in about 5 to 9 ms after such actions, and now takes about 0.6 ms.
- Co-op: after Apotheosis on a huge deck, the state check takes about 8 ms instead of about 20 with 10,300 cards. With 369 relics per player, checking the relics takes about 0.2 ms per player instead of 0.5.
- Fixed: with BaseLib, the co-op state check could miss cost changes made by some cards (Bullet Time making your hand free, for example). Players who all have the mod got the same result on every side, so games didn't desync.

## v0.10.0

- Co-op with huge decks: playing cards is much smoother. In my tests with two players at about 20,000 cards each, the slowest moments while playing cards quickly are now at about 90 to 130 fps instead of 55, and about 120 to 155 fps instead of 105 when playing with the mouse (your numbers will differ on another PC).
- Long runs no longer get slower and slower: with BaseLib, every finished combat stayed in memory until the end of the run. In my tests with 10,300 cards, memory at the end of a run is about 260 MB instead of 1.2 GB, and starting an Act 3 combat takes about 0.5 s instead of up to 1.6 s.
- Shorter freezes when entering a room: the game's memory cleanup after loading a room now runs in the background (about 0.1 to 0.25 s instead of 0.3 to 0.65 s in my tests with 10,300 cards).
- With Limitless: combats start faster after the first one of a session (in my tests with 10,300 cards, preparing the deck takes about 0.14 s instead of 0.27 s).
- No more error written to the game's log at every input when your settings still hold old controller actions that no longer exist (hundreds per card played).
- Fixed: after a relic that changes card costs was removed (Spiked Gauntlets, for example), the co-op state check could differ from the game's own. Players who all have the mod got the same result on every side, so games didn't desync.

## v0.9.0

- Much smoother combat with huge decks. In my tests with about 32,000 cards, playing cards now runs at about 170 fps instead of 65, and the slowest moments of an end of turn at about 120 fps instead of 17 (your numbers will differ on another PC).
- Fewer short freezes while cards are played: the game's memory cleanups now wait for a moment when nothing is animating. New option, on by default: it uses a few hundred MB more memory in combats with 1,000 cards or more.
- Co-op with huge decks and Limitless: in my tests with 10,000 cards, the longest freezes when ending a turn are now about 0.1 s instead of 0.35 s, and most turns no longer have any freeze of 0.1 s while cards are played.
- Reshuffling thousands of cards no longer freezes the game for minutes: a steady stream of cards flies to the pile instead of one per card. Small piles look the same. New option, on by default.
- No more freeze when Dampen weakens a whole deck (the Knights elite): in my tests with 8,400 cards, the longest freeze at the end of that turn is under 0.1 s instead of 1.3 s.
- Apotheosis on a huge deck: about 0.3 s instead of 1 s with 32,000 cards in my tests.
- Fixed: since v0.7.0, some optimizations weren't really running, the fast deck view sorting among them.
- Fixed: with Limitless, the mod kept your last run in memory after you went back to the main menu.
- The game starts more smoothly: the mod installs its optimizations over a few frames instead of all at once.
- Better at surviving game updates: when an update changes the game, even fewer optimizations switch back to the normal game, and only the part relying on the changed code.

## v0.8.0

- Much shorter freeze when an enemy afflicts your whole deck (the Spectral Knight's Hex in the Knights elite) with Limitless stacked enchantments: in my tests with a 4,100-card deck, about 2 seconds instead of 10 (the unmodified game freezes for about 5 minutes there; your numbers will differ on another PC).
- Co-op with huge decks: the state check after every action produces far less garbage, so the short freezes while everyone plays cards are mostly gone. In my tests with a 4,100-card deck, the slowest moments while playing cards went from about 10 fps to about 25 fps (your numbers will differ on another PC).
- Card texts (descriptions, and Limitless's stacked enchantment lines) are built with much less memory churn, so the hand refreshes more smoothly after each action.

## v0.7.0

- Game beta branch: every optimization now works there too, including the faster damage calculation, the remaining effects and the first-turn speedup that were still off.
- Better at surviving game and mod updates: when an update changes the game, only the optimizations that depend on the changed code switch back to the normal game. Before, an update that only shuffled some internal names could switch off far more than needed.
- More robust: if an error ever happened inside the optimizations while the game resolves an effect, that effect now finishes normally and the optimization turns itself off for the session.
- Faster game start: in my tests the mod now loads in about 0.3 s instead of almost 1 s (your numbers will differ on another PC).

## v0.6.4

- Game beta branch: most optimizations that were off there work again, including the most important ones for huge decks (skipping the cards that don't react to each effect, finding which pile a card is in, and with Limitless, saving stacked enchantments). Still off on the beta for now: the faster damage calculation, a handful of effects, and a small first-turn speedup.

## v0.6.3

- Clearer description of the instant combat animations option in the settings menu: outside of fights nothing changes, and in co-op it only affects your own screen.

## v0.6.2

- Fixed: the fast combat start kept skipping animations for the whole fight in solo, so attacks and enemy turns played almost instantly. It now only speeds up the combat loading (entering the fight and the relics that trigger at the start of combat); your turns and the enemies' turns play at the game's normal pace again.
- New option, off by default: instant combat animations. Every fight plays without animation waits. Outside of fights, nothing changes. In co-op it only affects your own screen: the other players still see the normal animations.

## v0.6.1

- Fixed: on the game's beta branch, combat broke from the first fight (cards not loading, shown as error cards), even with the mod's switches turned off. A part of the mod that doesn't fit your game version is now skipped when the game starts, and that part keeps the normal game behavior.
- If a part of the mod ever causes an error during the game, it turns itself off for the session and the normal game takes over.
- With BaseLib: if the mod is switched off when you start the game, none of it is loaded at all. Switching it off still takes effect right away; switching it back on then applies the next time you start the game.

## v0.6.0

Much smoother combat and card lists with very large decks, and a translated settings menu.

- Smoother combat with very large decks: in my tests at about 32,000 cards, playing cards ran at about 52 frames per second instead of 29, and the end of the turn at about 30 instead of 17, with shorter memory pauses (your numbers will differ on another PC).
- With BaseLib: scrolling the draw pile, discard pile or deck view with a huge deck is smooth again, even when dragging the scrollbar, and the pile view opens faster. New switch: BaseLib card type line.
- The faster combat start now applies from the first relic instead of from 50 relics. In solo, a new slider in the settings sets how many relics it starts from; in co-op it's always on, so every player starts at the same pace.
- The settings menu is translated into every language the game offers and follows the game's language (English otherwise). The top of the page now says what co-op requires.
- If another mod changes the same part of the game as one of the optimizations, that optimization's tooltip names the mod (that part keeps the normal game behavior, as before).

## v0.5.0

Copying thousands of cards no longer freezes or crashes the game, and turns are a bit faster.

- Campfire clone with a huge deck: much faster. In my test (Limitless' stacked Clone enchantment, 4 Bing Bongs copying every new card), the deck went from 16,840 to 85,240 cards: over a minute and a half before, often ending in a black screen or a crash; now about 14 seconds.
- Reflections (the event whose Shatter choice copies your whole deck): about 6 times faster at Instant speed, and much smoother at the other speeds.
- Relics that trigger on every new card (like Bing Bong) no longer fill the screen with thousands of flashes at once, which blacked out the screen and could crash the game: a relic flashing several times at the same moment now shows one flash. New switch: Merge repeated relic flashes.
- Turns are about 10% faster with huge decks.
- Settings menu (with BaseLib): a switch that can't work in your setup (Limitless not installed, a game update, an error) is greyed out, and hovering it tells you why.

## v0.4.0

With huge decks (8,000+ cards), a turn now takes about half as long as with v0.3.0, and much of Limitless' and BaseLib's work optimized.

- Co-op: every player now needs the mod, with the same version (the game checks it when someone joins). With huge decks, a player without the mod starts every combat far behind the others, and the game drops the actions played in the meantime: desyncs or a frozen run. This was already the case with earlier versions.
- The faster combat start is always on in co-op (its switch now only applies to solo), so every player starts the combat at the same pace.
- Turns are faster at 8,000+ cards: a turn of 4 plays and its end takes about half the time of v0.3.0, with far fewer memory pauses. The 59 cards that look through your piles, played one by one, also take about half the time.
- With Limitless: stacked enchantments no longer rebuild their saved copy after every action when nothing changed (same content kept). This was the biggest cost of playing cards with thousands of enchanted cards, together with the save data BaseLib attached to every rebuilt copy.
- New switch in the settings: Limitless enchantment copies. The Limitless-only switches now appear unticked when Limitless isn't installed, and ticked once it is.
- Safer: card reshuffles are handled even when another effect reorders the draw pile, and the co-op safety check compares against a fully unoptimized game.
- Smaller download (about 450 KB instead of 640 KB): the mods screen image is now a high-quality JPEG (242 KB instead of 433 KB, no visible difference), and the debug symbols are inside the DLLs (error logs keep their line numbers).

## v0.3.0

Faster turns with huge decks.

- With 8,000+ cards, playing cards and ending your turn is about 20% faster than in v0.2, and the longest freezes during a turn are about halved.
- Cards that look through your draw pile, like Hidden Gem, no longer freeze the game for seconds.
- Less memory churn during combat.
- Hovering an enemy no longer rebuilds its tooltip after every action when nothing changed (it still updates when something does).
- Three new switches in the settings: effect listener lists, skip non-reacting cards, creature hover tips.

## v0.2.3

- BaseLib is now optional. Some players have reported problems with BaseLib: this mod now works without it. BaseLib only adds the settings menu (Mod Configuration → Big Deck Optimization); without it, the bdopt console command still turns improvements on or off until you quit the game.

## v0.2.2

- New, cleaner image on the mods screen and the Workshop page.

## v0.2.1

- The settings are now in the game's settings menu, under Mod Configuration → Big Deck Optimization (from BaseLib's mod configuration). BaseLib is now required; on the Workshop it is installed with this mod.
- The mod has its own image on the mods screen.
- Switches turned off in ModConfig with v0.2.0 are not carried over: everything starts on again.

## v0.2.0

Huge decks are now playable well past 10,000 cards.

- With 8,000+ cards and hundreds of relics, entering a combat takes about 4 seconds instead of half a minute.
- Playing cards and waiting in combat are smooth again, even with BetterSpire2 installed.
- The freeze at the end of a combat is mostly gone.
- With 50+ relics, the relic effects at the start of a combat skip their animation pauses (same effects, just faster). Can be turned off.
- Co-op: no more multi-second freezes from the mod's own safety checks with very big decks.
- New settings: each improvement has its own switch (`bdopt <name> off` in the console).

## v0.1.0

First public release, for Slay the Spire 2 v0.107.1.

- Co-op: the game checks the full combat state after every action on every player's machine. With huge decks and relic counts it took up to 1.7 s per action (2830 combat cards, 370 relics); now ~40 ms, with the exact same result.
- Combat: the refresh after every action (card costs, hand, intents, enchantment values) is 4–12x faster with huge decks.
- Deck view and other card grids: sorting no longer freezes the game (30–110 ms → under 5 ms), opening or sorting a grid stutters less (~2.5x), and with Limitless installed, scrolling enchanted cards no longer rebuilds every enchantment tab.
- Relic bar: hundreds of relics no longer slow down every mouse move.
- Client-side only: other players don't need the mod.
