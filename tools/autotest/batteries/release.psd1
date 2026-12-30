# The release checks of docs/RELEASE.md section 1 as a battery: powershell -File tools\autotest\battery.ps1 -File tools\autotest\batteries\release.psd1
# (see battery.ps1's header for the schema). Scenario lists are examples: keep them in step with the checklist.
# How the steps share the PC (docs/RELEASE.md, "How a battery runs"): every headless solo session of every series draws from one
# slot pool ($SlotPool in parlib.ps1, BDTEST_SLOTS), longest first; -Jobs only caps one series. The pace-independent steps run on
# both copies at once; what times something or uses the game's own port runs alone.
@{
    Name = 'release'
    Jobs = 14          # the whole pool: every series is given the same cap, never half each
    TimeoutSec = 7200
    Config = 'Debug'
    Env = @{ BDTEST_WORKSHOP = 'C:\steamcmd\steamapps\workshop\content\2868840' }
    Copies = @(
        @{ Name = 'pub';  Dir = 'C:\Games\StS2-public-0.111.1' }
        @{ Name = 'beta'; Dir = 'C:\Games\StS2-beta-0.115.0' }
    )
    Blocks = @(
        # Solo sessions: the par lists of both copies and the sweeps of both copies (one parsweep-all -GameDir pub,beta), in one pool.
        @{ Name = 'solo'; Mode = 'Parallel'; Steps = @(
            # Declared first: its sessions, the longest, wait in the queue before the other steps fill the pool (declared later, they
            # started 5 min in on 2026-12-29).
            # The 8,400-card ones (RELEASE.md, "Deck size"): once per release, on one version (the public one), a few paths only run at
            # large sizes: turns-off with hookskip-on (compare-with), pile-cards-off with -on and -verify, the hover tips at 8k. In the
            # pool from the start, beside the rest (2026-11-29): pile-cards-off, the longest session of the battery (~45 min), takes the
            # first slot (longest first), turns-off (~23 min) the next. They used to be made alone after this block (-AloneNames, one
            # at a time: ~70 min with one game on the PC, every -Fresh battery), because beside other sessions pile-cards-off once hit
            # a 2,400 s timeout; its timeout is 5,400 s now (its scenario's line, par.ps1 -ScenarioTimeouts), and on 2026-11-28 it ran
            # 2,675 s beside a full pool, as long as alone. An 8,400-card session takes ~1.6 GB (measured 2026-11-29): -Jobs 3 caps
            # this series, the memory guard holds every start.
            @{ Name = 'ab-8k'; Copies = @('pub'); Script = 'par.ps1'; TimeoutSec = 7200; Args = @('-Names', 'turns-off,hookskip-on,pile-cards-off,pile-cards-on,pile-cards-verify,hover-tips-8k', '-GameDir', '{copy}', '-Jobs', '3', '-UseBaselines', '-TimeoutSec', '3000') }
            @{ Name = 'solo-ab'; Par = 'ab-2k-off,ab-2k-on,audit-toggles-2k,audit-conflict-ab,audit-listeners-ab,combats3-2k-off,combats3-2k-on,outside-2k-off,outside-2k-on,shuffle-off,shuffle-on,audit-conflict-saves'; Args = @('-UseBaselines', '-TimeoutSec', '1800') }
            @{ Name = 'solo-snapcheck'; Par = 'snapcheck-5k-a-off,snapcheck-5k-a,snapcheck-5k-b-off,snapcheck-5k-b'; Args = @('-UseBaselines', '-TimeoutSec', '1800') }
            # SaveBackupCheck (v0.113+; on v0.111 the pair and the control end at requiregame, the bench says "not needed"): its off
            # side turns only save_check off, so no baseline.
            @{ Name = 'solo-savecheck'; Par = 'savecheck-off,savecheck-on,savecheck-wrong,savecheck-bench'; Args = @('-TimeoutSec', '1800') }
            # The scenarios added by the audit rounds since v1.2.0 (SaveReadDecode, CombatCards, FirstTurn, hover tips, the foreign
            # shapes, DeckCountMemo, SortKeys partonly, the G rules). -UseBaselines: ten of its mod-off sides are real vanilla ones
            # ('cmd bdopt off' first: combatcards-2k, wrong-1k, firstturn-2k, foreign-firstturn-1k, deckcount-wah, deckcount,
            # foreign-gates-1k, foreign-hookfilter-2k, limitless-gated-2k, handselect), read from the baselines; the others
            # (saveread-off, foreign-limitless-u/umax/l-2k-off) turn only their own option or settings off and run this mod's code:
            # never cached whatever the flag says.
            @{ Name = 'solo-new'; Par = 'saveread-on,saveread-off,saveread-serve-on,saveread-wrong,saveread-bench,saveread-transpiler,combatcards-2k-on,combatcards-2k-off,wrong-combatcards-1k-on,wrong-1k-off,firstturn-2k-on,firstturn-2k-off,foreign-firstturn-1k-on,foreign-firstturn-1k-off,foreign-firstturn-controls,firstturn-selftest,hover-tips-prefixes,hover-tips-transpiler,hover-tips-ctl,foreign-parts-roprefix,foreign-walkgetters,foreign-limitless-u-2k-on,foreign-limitless-u-2k-off,foreign-limitless-umax-2k-on,foreign-limitless-umax-2k-off,foreign-limitless-controls,deckcount-wah-on,deckcount-wah-serve-on,deckcount-wah-off,deckcount-inplace-wrong,deckcount-on,deckcount-off,sortkeys-partonly-10k,foreign-gates-1k-on,foreign-gates-1k-off,foreign-hookfilter,foreign-hookfilter-2k-on,foreign-hookfilter-2k-off,limitless-gated-2k-on,limitless-gated-2k-off,foreign-limitless-l-2k-on,foreign-limitless-l-2k-off,foreign-controls,wrong-clonememo-1k-on,wrong-hookfilter-1k-on,wrong-hookskip-1k-on,wrong-listenercache-1k-on,wrong-moved-1k-on,wrong-pile-1k-on,wrong-pilebits-1k-on,wrong-recalc-1k-on,wrong-reserialize-1k-on,wrong-segments-1k-on,wrong-segmoves-1k-on,wrong-segshifts-1k-on,wrong-segsubs-1k-on,wrong-snapcard-1k-on,wrong-trusted-1k-on,audit-conflict-display-1k-on,sortkeys-conflict-1k-on,deckcount-wrong,audit-deckcount-conflict,audit-deckcount-fault,handselect-on,handselect-off'; Args = @('-UseBaselines', '-TimeoutSec', '1800') }
            # The owner-approved premises and the foreign-shape pairs of docs/RELEASE.md (items "Foreign patches judged by their shape" and
            # "Owner-approved premises"), the pile-cards pair and the sort-keys controls (v0.113+: v0.111 ends them at requiregame): every
            # pair compared by name, the controls by their expect lines. Mod-off sides from the baselines (all start with 'cmd bdopt off').
            @{ Name = 'solo-premises'; Par = 'relicflash-mods-on,relicflash-mods-off,relicflash-display-on,relicflash-display-off,relicflash-ctl-on,relicflash-ctl-off,relicflash-sfx-on,relicflash-sfx-off,relicflash-deep-on,relicflash-deep-off,hover-tips-display-on,hover-tips-display-off,sortkeys-premise-1k-on,sortkeys-premise-1k-off,foreign-shapes-2k-on,foreign-shapes-2k-off,foreign-needless-2k-on,foreign-needless-2k-off,foreign-il-2k-on,foreign-il-2k-off,foreign-helpers-2k-on,foreign-helpers-2k-off,foreign-flights-2k-on,foreign-flights-2k-off,foreign-bodyonly-2k-on,foreign-bodyonly-2k-off,foreign-namegate-1k-on,foreign-namegate-1k-off,foreign-dmgbridge-1k-on,foreign-dmgbridge-1k-off,foreign-walkreuse-1k-on,foreign-walkreuse-1k-off,pile-cards-2k-on,pile-cards-2k-off,relicflash-lazy-on,relicflash-scene-ctl,hover-tips-move,sortkeys-wrong,sortkeys-violate-1k-on,sortkeys-postcombat,foreign-walkreuse-ctl,foreign-needless-controls,foreign-helpers-controls,foreign-flights-controls,foreign-keptmemo-ctl,foreign-keptmemo-fault-ctl,spirefield-interfaces'; Args = @('-UseBaselines', '-TimeoutSec', '1800') }
            # The positive controls, checks and audits of RELEASE.md that run headless on one copy (no pair: each judged by its own
            # expect lines and judge.py). guard-async-on compares with guard-async-ref (same list). -UseBaselines: only
            # movecap-1k-off is a real vanilla mod-off side (read from the baselines); the rest has no mod-off twin and runs each time.
            # Added 2026-11-21 (audit of the checklist).
            @{ Name = 'solo-controls'; Par = 'snapcheck-purehooks,snapcheck-purehooks-wrong,snapcheck-apotheosis,snapcheck-apotheosis-wrong,relics-scalarblind,relics-scalarblind-verifier,pileindex-nested-limit,rebuild-control,rebuild-check,guard-checks,guard-async-ref,guard-async-on,walkcode-check,audit-idlebuttons,audit-parts-visible,movecap-1k-off,movecap-1k-on,clonememo-cap,clonememo-check,snapcheck-hooks,modelstack-badges,audit-finished-room-on,audit-verifier-relics,audit-gc-latency,audit-languages,conflict-check,audit-walk-conflict,preflight-check'; Args = @('-UseBaselines', '-TimeoutSec', '1800') }
            # solo-pace: no -UseBaselines on purpose. pace-vanilla starts with 'cmd bdopt off' but is not named -off (never a baseline
            # job), pace-off turns one option off (runs this mod's code): the flag would change nothing, and these time the combat
            # start, so each must run in this battery.
            @{ Name = 'solo-pace'; Par = 'pace-vanilla,pace-off,pace-on,pace-instant,effects-check,release-checks'; Args = @('-TimeoutSec', '1800') }
            # -Fresh always: the one step whose vanilla sides are made anew at every release (the others read the baselines).
            @{ Script = 'vanillacheck.ps1'; Args = @('-GameDir', '{copy}', '-Jobs', '{jobs}', '-Fresh') }
            @{ Name = 'parsweep-all'; Once = $true; Script = 'parsweep-all.ps1'; Args = @('-GameDir', '{copies}', '-Jobs', '{jobs}', '-UseBaselines') }
            # The pace-independent steps, beside the solo steps (RELEASE.md, "How a battery runs"): each takes its own kept slot of
            # 80-89, mutations' sessions use the pool. Their own block before 2026-11-29 (13 min, mutations the longest).
            @{ Script = 'settings.ps1'; Args = @('-GameDir', '{copy}') }
            @{ Script = 'baselib-optional.ps1'; Args = @('-GameDir', '{copy}') }
            @{ Script = 'limitless-switches.ps1'; Args = @('-GameDir', '{copy}') }
            @{ Script = 'started-off.ps1'; Args = @('-GameDir', '{copy}') }
            @{ Script = 'mutations.ps1'; Args = @('-GameDir', '{copy}', '-Jobs', '{jobs}') }
        ) }
        # Co-op: one pair of mod-off sessions at a time per copy (-OffJobs 1), the mod-on pairs beside it (-Jobs 3), mod-off sides from
        # the baselines. Both copies at once (Exclusive, copy by copy, before 2026-12-30): each pair has its own slot and port, and its
        # longest frame (NETWORK MARGIN) says when the load brings it near a disconnect.
        @{ Name = 'coop'; Mode = 'Both'; Steps = @(
            # Only coopfast has a mod-off twin: coop and coopclone play the full reference deck, whose vanilla combat start outlasts
            # the network timeout (their twins could never pass): their peers are compared only.
            @{ Name = 'coop'; Script = 'parcoop.ps1'; Args = @('-Names', 'coop,coopclone,coopfast', '-GameDir', '{copy}', '-OnOff', '-OnOffNames', 'coopfast', '-UseBaselines', '-OffJobs', '1', '-Jobs', '3') }
            # The foreign patches in co-op, peers compared only: its mod-off twin (the reference run's deck) stalled on both copies on
            # 2026-11-22 (host frames of 11-12 s, a peer left), as coop's and coopclone's twins can't finish; the foreign shapes'
            # on/off equivalence is the solo foreign-* pairs' (solo-premises).
            @{ Name = 'coop-foreign'; Script = 'parcoop.ps1'; Args = @('-Names', 'coop-foreign', '-GameDir', '{copy}', '-Jobs', '3') }
            # audit-coopdeath: peers only (its players' actions interleave, RELEASE.md), added 2026-11-21.
            @{ Name = 'coop-misc'; Script = 'parcoop.ps1'; Args = @('-Names', 'audit-cooptoggle,coopinstant,effects-coop,audit-coopdeath', '-GameDir', '{copy}') }
            # Players' state checks all work the host's way (CoopStateSync, v1.3.5): options off on one side, a player who can't, both
            # in the middle of a run; then through a co-op save loaded again.
            @{ Name = 'coop-sync'; Script = 'parcoop.ps1'; Args = @('-Names', 'coopsync-follow,coopsync-hostoff,coopsync-cannot,coopsync-midrun,coopsync-hostmid', '-GameDir', '{copy}', '-Jobs', '2') }
            @{ Script = 'coop-load.ps1'; Args = @('-GameDir', '{copy}'); Closing = '^coop-load done: ' }
        ) }
        # Alone: coop-modetag uses the game's own port (slot 70), started-off-nomenu sets the copy's menu DLL aside.
        @{ Name = 'coop-alone'; Mode = 'Exclusive'; Steps = @(
            @{ Script = 'coop-modetag.ps1'; Args = @('-GameDir', '{copy}') }
            @{ Script = 'started-off-nomenu.ps1'; Args = @('-GameDir', '{copy}') }
        ) }
        # Four-player co-op: coop4 and coop4leak side by side (slots 49-52), one copy at a time.
        @{ Name = 'coop4-pub'; Mode = 'Parallel'; Copies = @('pub'); Steps = @(
            @{ Name = 'coop4'; Script = 'coop4.ps1'; Args = @('-Name', 'coop4', '-GameDir', '{copy}') }
            @{ Name = 'coop4leak'; Script = 'coop4.ps1'; Args = @('-Name', 'coop4leak', '-GameDir', '{copy}') }
        ) }
        @{ Name = 'coop4-sync'; Mode = 'Both'; Steps = @(
            @{ Name = 'coopsync4'; Script = 'coop4.ps1'; Args = @('-Name', 'coopsync4', '-GameDir', '{copy}') }
        ) }
        @{ Name = 'coop4-beta'; Mode = 'Parallel'; Copies = @('beta'); Steps = @(
            @{ Name = 'coop4'; Script = 'coop4.ps1'; Args = @('-Name', 'coop4', '-GameDir', '{copy}') }
            @{ Name = 'coop4leak'; Script = 'coop4.ps1'; Args = @('-Name', 'coop4leak', '-GameDir', '{copy}') }
        ) }
        # Rendered run.ps1 steps (timings, the screen): alone on the PC, copy by copy.
        @{ Name = 'rendered'; Mode = 'Exclusive'; Steps = @(
            @{ Name = 'solo-8k'; Script = 'run.ps1'; Args = @('-Name', 'solo-8k', '-GameDir', '{copy}', '-TimeoutSec', '1500') }
            @{ Name = 'fast-start-check'; Script = 'run.ps1'; Args = @('-Name', 'fast-start-check', '-GameDir', '{copy}', '-TimeoutSec', '1500') }
            @{ Name = 'memory-on'; Script = 'run.ps1'; Args = @('-Name', 'memory-on', '-GameDir', '{copy}', '-TimeoutSec', '1500') }
            @{ Name = 'menu-languages'; Script = 'run.ps1'; Args = @('-Name', 'menu-languages', '-GameDir', '{copy}', '-TimeoutSec', '1500') }
        ) }
        # Extra Workshop mods most players combine: same scenarios with the mods enabled. Both: step by step, the two copies at once
        # (2026-11-29; Exclusive, copy by copy, before): BDTEST_EXTRA_MODS fills the copy's test mods folder (Get-TestModsDir), which every series on that
        # copy shares (Add-TestMods refuses another set while one is held), so two steps never overlap on one copy; each copy has its own.
        @{ Name = 'extra-mods'; Mode = 'Both'; Steps = @(
            # Not duplicates of solo-ab / solo-pace / solo-new although the scenario names repeat: BDTEST_EXTRA_MODS puts other mods in
            # the game (what is patched, the baseline key), and effects-check here checks the effects next to them. Checked 2026-11-22:
            # no other scenario of this battery runs twice with the same mods and settings (names and script bodies compared).
            @{ Name = 'extra-ab'; Par = 'ab-2k-off,ab-2k-on,outside-2k-off,outside-2k-on,effects-check'; Args = @('-UseBaselines'); Env = @{ BDTEST_EXTRA_MODS = 'SpeedX,ModConfig,sts2unlimited' } }
            # RitsuLib's hidden IL hooks next to ExtraScopes' first-turn filters.
            @{ Name = 'extra-ritsu'; Par = 'firstturn-real-2k-on,firstturn-real-2k-off'; Args = @('-UseBaselines'); Env = @{ BDTEST_EXTRA_MODS = 'STS2-RitsuLib' } }
        ) }
    )
}
