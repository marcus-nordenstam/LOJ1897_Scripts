; ----------------------------------------------------------------------------
; tunables.mc - shared tunable constants.
; ----------------------------------------------------------------------------


; Population homeostat tunables (constants). target_population is the carrying
; capacity both the per-NPC emigration (population-pressure) and the sparse-side
; immigration valve steer toward. The emigration count/pressure knobs were retired
; with the homeostat_emigration world valve - outflow is now per-NPC and organic.
(define-const k-homeostat-target-population 200.0)
(define-const k-homeostat-immigration-pressure 0.90)

; The hours a place of business keeps: errands to a board, an office or a counter are
; picked between them.
(define-const k-business-open-hour 8)
(define-const k-business-close-hour 17)
; Days between a job-seeker's readings of the parish job board.
(define-const k-board-visit-days 30)

; The clock hours of a day: (time hour) runs from 0 to one less.
(define-const k-clock-hours 24)


; Labour market: the wealth ceiling above which an NPC does NOT seek waged work (the
; independently wealthy). Wealth is the {@self wealth ?w} belief (~0..1.25, balance/120);
; only the genuinely rich clear this bar. A seeker with no wealth belief yet is treated
; as needing work (the gate defaults them in).
(define-const k-seek-job-wealth-ceiling 1.0)

; Labour market: the staff establishment an org carries when nothing authors one. The
; public orgs declare their headcount (public_orgs employee-count); a cornerstone or
; emergent business does not, so it is chartered with this many staff posts.
(define-const k-default-staff-posts 2)

; The monthly base rate a LAWFUL grievance outlet (confess / report) rolls at, before
; its own base weight and the actor's drive. The unlawful outlets use (crime-scale)
; instead - this is its lawful twin, kept at the same magnitude so a lawful and an
; unlawful response to the same grievance stay comparable.
(define-const k-grievance-rate 0.1)

; Grievance tilt swings: how far one dimension at 0 or 1 moves its category
; multiplier off the 1.0 baseline. Trait is dispositional (larger), mood transient
; (smaller); each held rationalisation adds k-justify-per to the (1 + discount) wrap.
(define-const k-trait-swing 0.2)
(define-const k-mood-swing 0.15)
(define-const k-justify-per 0.1)

; The devoutness that makes attending his parish's services a standing duty.
(define-const k-devout-min 0.6)

; Routine-drive tilt swings (worship / work). Larger than the crime buckets': a
; drive aspect carries ONE or TWO trait rows, so each needs a wider spread to give
; the diligent-vs-shirker / devout-vs-lax spread off a single trait.
; The in-band VALUE a work shift carries before the disposition tilt. A bare (declare-utility <band>)
; takes the band's default value, so the shift has to be authored on that same scale or the
; commute (a bare (declare-utility duty)) permanently outranks being AT work and the work task never
; promotes.
(define-const k-work-drive-value 600.0)
(define-const k-drive-trait-swing 0.6)
(define-const k-drive-mood-swing 0.3)

; Suicide despair gate: the act fires only when despair (= stress x (1 - contentment))
; and withdrawal both clear these floors; the witnessed ideation is minted regardless.
(define-const k-suicide-despair-min 0.40)
(define-const k-suicide-withdrawal-min 0.55)

; The genetic model (human-traits.mc's authored knobs). heritability is the weight
; each PARENT carries in a newborn's continuous traits; what is left over pulls the
; child toward its own sex-mean, which is what holds population SD steady instead of
; collapsing generation over generation. The standout figures are the accentuation
; pass: how far past its mean a human's most extreme trait is pushed (~1.3 SD), and
; the spread that keeps forced standouts off the threshold.
(define-const k-trait-heritability 0.3)   ; per parent; 0.6 of the child, 0.4 the mean
(define-const k-standout-delta 0.20)
(define-const k-standout-jitter 0.12)

; The lineage anchor each origin class seeds. class-situation is re-derived over a
; life from breeding + prestige + wealth; breeding itself never moves.
(define-const k-breeding-upper 0.85)
(define-const k-breeding-middle 0.55)
(define-const k-breeding-lower 0.25)

; Whole weeks of gestation before a pregnancy delivers - the span the deliver rung
; measures against pregnant-when.
(define-const k-gestation-weeks 39)

; Odds that one coupling takes, and the years over which a woman can carry.
; Rolled by HAVE-SEX-WITH, so a marriage and an affair conceive alike.
(define-const k-conception-chance 0.1)
(define-const k-fertile-age-min 16)
(define-const k-fertile-age-max 49)

; How long a delivery occupies the mother.
(define-const k-birth-labour-minutes 240)

; The founder population: what fraction of the town's residential buildings seat a
; founder at populate, and the adult age band each is minted into.
(define-const k-founder-density 0.2)
(define-const k-founder-age-min 20)
(define-const k-founder-age-max 49)

; The youngest a founder may be and still head one of the town's chartered institutions.
(define-const k-founding-head-age-min 25)

; The minutes the clerical admission of an immigrant takes.
(define-const k-admission-minutes 30)

; Minimum minutes a `go` act occupies, even for a ~0-distance hop (a venue right next
; door, or a re-go to where you already stand). Floors the completion cadence so an NPC
; cannot re-deliberate every simulated minute - defense-in-depth against destination
; thrash. Small enough not to distort real travel; the real fix for "why re-go at all"
; is the arriving chain firing its purpose act (see at-place-kind).
(define-const k-go-travel-floor-min 1.0)
; A destination with no place to walk to - a kind, a thing known nowhere - is a day's errand.
(define-const k-default-errand-min 480.0)

; THE STEERED WALK. The pace a man holds on foot (m/s), the same at both hosts: Merlin's
; (move ..) steps at it, and Grym's character integrator settles at it. And the NAV-STEERED
; turn rates (rad/s) - the player's input responsiveness is his own and never read from here.
(define-const k-walk-speed-mps 1.4)
(define-const k-walk-delib-turn-rate 4.0)
(define-const k-run-speed-mps 5.75)
(define-const k-run-delib-turn-rate 12.0)
; SUPER-RUN is the player debug sprint - five times a run, and nothing an NPC
; proposes. The turn rate stays the run's: a man who cannot steer at speed is
; no use for crossing the town to look at something.
(define-const k-super-run-speed-mps 28.75)
; How fast a steered man gets up to pace (m/s^2): a run's is a sprinter's start, at its pace in
; about 0.7 s, and the walk and the debug sprint take as long to reach theirs.
(define-const k-walk-accel-mps2 2.0)
(define-const k-run-accel-mps2 8.0)
(define-const k-super-run-accel-mps2 40.0)
; A presented walker has ARRIVED when his centre stands within this of his spot across the
; floor, and sets his own /succ.
(define-const k-walk-arrive-m 0.1)
; A walker who has not drawn this much closer to his spot in walk_lock_seconds cannot get
; onto it: something stands in the way, so the spot is refused and the walk fails, and
; whoever wanted him there finds him another.
(define-const k-walk-lock-progress-m 0.05)
(define-const k-walk-lock-seconds 3.0)
; OPEN / CLOSE: how long a door swings or a drawer slides, from shut to fully open.
(define-const k-open-seconds 1.0)

; The household cook's public-bb claim lifetime, in sim seconds: how long a posted claim
; keeps the rest of the household from claiming the kitchen.

; The utility of taking up a hail he is not bound to, in the want band - whom he is answering is the
; act's own utility (act-utility) - and in the obligation band from a man he answers to and from a law
; officer: both above a Sunday's church (the band default), the officer the higher.
(define-const k-hail-want-value 500.0)
(define-const k-hail-answers-to-value 800.0)
(define-const k-hail-authority-value 900.0)

; What a partner's claims on him and a parting just past cost a pursuit in talk are fractions of
; (pursuit-cost): the want band's default.
(define-const k-pursuit-value 500.0)
; Once parted, pursuing a partner has its full utility again only after this long, from this floor.
(define-const k-partner-refresh-minutes 120.0)
(define-const k-partner-fresh-floor 0.2)
; The value span of one utility band (the engine's k_utility_value_max): what hailing a man who has just
; taken leave of him costs at first (rehail-awkwardness), falling to nothing over the hour after.
(define-const k-band-value-span 1000.0)
(define-const k-rehail-awkward-minutes 60.0)
; How much less utility pursuing a man has for each other participant of a talk he is in, so a crowd spreads
; over the free rather than piling into one circle.
(define-const k-partner-busy-weight 0.5)
; The most talks a man begins with one other within an hour before it is a thrash.
(define-const k-talks-with-one-man-an-hour 2)
(define-const k-talks-lately-seconds 3600.0)
; How long a man keeps from hailing one who turned his hail down.
(define-const k-turned-down-seconds 86400.0)
(define-const k-death-pin-seconds 604800.0)

; How far a voice carries, through walls or not: spoken, and called out - a hail, and the
; answers to one. The [k speech] and [k shout] sounds' radii (bounds/sounds.mc).
(define-const k-speech-earshot 8.0)
(define-const k-shouting-distance 10.0)

; The most beats a witness's telling holds: the runs of acts he names in one line.
(define-const k-told-beats 4)

; The most habits a witness gives in one line when nothing he saw answers.
(define-const k-told-habits 2)

; How long after an act a witness looks for what he did next: what he did after it is begun within it.
(define-const k-next-act-seconds 43200.0)

; How many acts of one run a witness tells as what kept going on, not what was going on: two
; glasses are "she was drinking claret", three "she kept drinking claret".
(define-const k-kept-times 3)

; How close the player stands to a man, box to box, before he can hail him.
(define-const k-hail-reach 2.0)

; How far a man in a talk stands from whom he talks to, box to box: no nearer than the first, no
; further than the second (tasks/take-talk-spot-task.mc).
(define-const k-talk-spot-near-m 1.0)
(define-const k-talk-spot-far-m 3.0)

; How long a man who places himself in a talk may talk from where he joined it before he stands in his
; spot, and how many walks one placing in a talk takes at most (thinks/audit/audit-talk-*.mc).
(define-const k-talk-spot-grace-s 60)
(define-const k-talk-spot-max-moves 4)

; The kitchen-larder doctrine numbers, in PERSON-DAYS of food (1 prop = 1
; person-day; only a home supper consumes, so a 4-head household eats 4 per
; sim-day). Target 16 = ~4 sim-days; the low-water refill (a basket of 8) puts
; the cook at the counter every OTHER sim-day - pure count-driven cadence.
; larder_target MUST match weapon_seed.h k_home_starter_larder.
(define-const k-larder-target 16)
(define-const k-larder-low-water 8)
; One basket: what the cook carries home in one trip. MUST stay under the
; hand's grip capacity (single-valued once bag-as-stack lands).
(define-const k-carry-cap 8)

; k-threat-grace-days: the days a threat gives its victim before the coercer carries it out.
(define-const k-threat-grace-days 7)
; k-arranged-match-grace-days: the days a father gives a daughter to wed the man he chose.
(define-const k-arranged-match-grace-days 180)

; Days a priest may leave a body he knows of unburied, the coroner's month included, before
; his obligation to bury it strains him.
(define-const k-burial-grace-days 90)

; How long after a meal a man still reckons a time from it: "it was after my supper, so ..".
(define-const k-time-anchor-hours 6)

; The politeness above which a man who feels nothing for a misfortune he is told of shows a
; sympathy he does not feel.
(define-const k-courtesy-politeness 0.6)
