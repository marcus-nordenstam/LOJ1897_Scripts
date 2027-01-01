# CLAUDE.md - Legends of Justice: 1897 Game Scripts

This is the ground-truth for all Merlin behavioural scripts, ontology, environment, nat_lang
and other scripts relating to the Legends of Justice: 1897 video game.

The Dropbox path `E:/Dropbox/CnE/LOJ1897/Game/Content/Merlin/` is a mirror copy
updated by the GrymEngine Player's CMake publish build - do NOT treat it as authoritative.

THERE IS ONE CORPUS, and it is `scripts/` - the module root every process loads (the
directory holding merlin_limits.txt + ontology/ + rules/). The old `historical/` and
`interactive/` split is GONE: a mind is simulated at PRESENTED LOD (near the camera,
animated, real motors) or UNPRESENTED LOD (out of view, movement by relocation at
completion), msim pins every mind to unpresented, and where behaviour differs by LOD the
difference is AUTHORED inside the rules, never expressed by which folder a rule sits in.
The corpus language is `.mc`; `.hs` and `.ms2` are dead extensions.

scripts/
    rules/          THE behaviour corpus, loaded whole.
                    actions/   one (action ..) per file - the physical primitives
                    tasks/     one (task ..) per file - orchestrators and concrete tasks
                    intenders/ the (intender ..) rules, <topic>-intender.mc
                    drivers/   the (driver ..) rules, shortcut and intent-headed, <topic>-driver.mc
                    thinks/    the (think ..) rules, <topic>-think.mc, plus audit/ and
                               classify/: one classify-* think per file, banding what a
                               mind already believes
                    reflexes/  the reflex rules
                    legacy/    dead .evt files, kept for reference only
    funcs/          shared and engine-called funcs: a (define-func ..) two or more files use,
                    or one the engine calls (run-physiology at each act completion,
                    adopt-heard-msg per utterance, the /nightly town post). A func or constant
                    one file uses lives in that file, beside its rule
    consts/         the shared named constants, (define-const k-<name> <value>), read as the bare word
    tables/         authored data the rules and the engine read by table lookup
    ontology/       the game's ontology (.mon, one s-expr tree language): things.mon the physical
                    tree with its pops, concepts.mon the abstract tree, the name pools, states.mon
                    the relation definitions, attrs.mon + spatials.mon the attr /
                    spatial / struct definitions, ontology.mon the (using ..) index
    glisp/          the game scripts: main.glisp is the game, the rest start one story or one town
    stories/        the make funcs of the stories, cast from the town (funcs/casting.mc); loaded only
                    by a script that includes them
    gauntlets/      the behaviour gauntlets: one funcs file with the make func, scenarios and laws
                    (<name>.mc), included by one script per clock, <name>.glisp and <name>-real.glisp;
                    the suite is GrymEngine/src/tests/merlin/gauntlets/run_gauntlets.ps1
    boards/         the blackboard keys, public and private, each declared once
    bounds/         the sizes of the kinds no asset gives one
    descriptions/   the named descriptions, (define-description ..), written <name ..>
    dialogue/       the player's common questions
    chronicle/      the (chronicle ..) stream declarations: crime, told, verdict, tombstone
    nat_lang/       grammar packs and the phrasebook, for converting between the Merlin
                    knowledge representation and natural language
    interactive/    THE DEAD TREE, nothing loads it: .ms2 skill and reasoning files and a
                    knowledge/ folder, deleted file by file as each skill is ported into
                    rules/ or ruled dead. Do NOT author anything new here.

AUTHORING RULES live in `GrymEngine/src/lib/engine/merlin/CLAUDE.md` (the NPC behaviour authoring conventions) and are
enforced by mlint:

    E:/Repos/GrymEngine/out/build/release-clang-cl/apps/mlint/mlint.exe --rulebook E:/Repos/LOJ1897_Scripts/scripts/rules

Run it on every rule change, before committing. Exit 0 clean, 1 ISSUE findings, 2 corpus
load error; never commit NEW findings.

ROLE-IFY BY DEFAULT. Belief conditions on @self or on a candidate belong in cached
(role ..) filters (shared-witness joins, K:?x kind-cast identity, chain labels) and
(belief ..) sections; (when ..) asks only the clock and values already bound, (poll ..) what
nothing pushes, and a roll is its own (chance ..) section. What a rule needs only to start is
written (initially <condition>) where the condition would stand. Never write the 2-arg (believes @self {..}) - the
1-arg form is identical and cache-eligible.

THE SCRIPTS REPO MOVES WITH THE ENGINE. A Merlin baseline run names both repos' HEADs, and
an older checkout of this one will not reproduce it: a new table mints new terms, which
renumbers the hstr table and changes the run's digest.
