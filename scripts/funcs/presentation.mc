; ----------------------------------------------------------------------------
; presentation.mc - what a man LOOKS like, answered by the world rather than by
; the engine.
;
; GrymEngine owns the .spawn assets; which of them a given person wears is a fact
; about him - his sex and his standing - and so it is content. The host asks
; through mx_call and loads whatever comes back; it needs to know no label, no
; band and no table.
; ----------------------------------------------------------------------------

; npc_default_spawns - default character appearance for hsim-created NPCs.
;
; hsim-created NPCs (the murder victim / body, townsfolk, anyone the player
; walks up to) carry NO authored presentation. This table picks the default
; character .spawn each one renders as, by gender + class-situation.
;
; Read by (npc-spawn-file ?who) in funcs/presentation.mc, which the host calls
; through mx_call. The .spawn files are GrymEngine assets, but WHICH one a given
; man wears is a fact about him, so the choosing is content and lives here.
;
;   gender - matches the NPC's `gender` attr.
;   class  - matches the NPC's `class-situation` self-belief band.
;   file   - resolves against the project Content/Spawn directory.
;
; `any` is a CONVENTION, not a matcher wildcard: (table-match ..) compares cells
; literally, so a row's `any` matches only a filter that asks for `any`, which is
; what the catch-all query in (npc-spawn-file ?who) does after the exact query
; misses. A `[k ..]` filter never matches an `any` cell. Rows are tried
; top-to-bottom; the FIRST whose every filter matches wins.
;
; (Age / role refinement can be added later as extra fields; a reader that does
; not know a field ignores it, so adding one is additive.)
(define-table npc_default_spawns
  (fields gender class file)

  ; -- female (only FM_LowClass / FM_MidClass spawns exist; upper borrows MidClass) --
  (record [k female] [k upper]  FM_MidClass_01.spawn)
  (record [k female] [k middle] FM_MidClass_02.spawn)
  (record [k female] [k lower]  FM_LowClass_01.spawn)
  (record [k female] any                        FM_LowClass_01.spawn)

  ; -- male --
  (record [k male]   [k upper]  Male_Medium_UpperClass_01.spawn)
  (record [k male]   [k middle] Male_Medium_MiddleClass_01.spawn)
  (record [k male]   [k lower]  Male_Medium_WorkingClass_01.spawn)
  (record [k male]   any                        Male_Medium_WorkingClass_01.spawn))

; (npc-spawn-file ?who) - the character .spawn ?who renders as: the one a setup
; dressed him in with (setup-spawn-file ?who "<name>.spawn"), else by gender and
; class-situation, off the npc_default_spawns table. The rows are tried specific
; first and then the per-gender `any` catch-all, which is what a man with no
; settled standing falls back to - a newborn, or one the classifiers have not
; reached yet.
;
; Gender is an ATTR (it is on the body, and anyone can see it). Class-situation is
; a SELF-BELIEF (it is what he takes himself to be), so it is read from inside his
; own mind - which is also why the attr read comes first, before the mind is
; entered.
(define-func /spawn-body npc-spawn-file (?who)
  (attr ?who gender): ?g
  (enter-mind ?who)
  (bind @nothing ?class)
  (if {@self class-situation ?band}
      (then (bind ?band ?class)))
  (exit-mind)
  (bind (setup-spawn-file ?who) ?pinned)
  (cond (case (substantial ?pinned) ?pinned)
        (case (table-match npc_default_spawns gender ?g class ?class file ?exact) ?exact)
        (case (table-match npc_default_spawns gender ?g class any file ?catch-all) ?catch-all)
        (else @nothing)))

; How far a man's lips and jaw commit to each viseme as he speaks, 1 for an average speaker: the host
; asks once as it presents him, and whatever he does not hold leaves the dial at an average speaker's.
(define-table speech_style_by_class
  (fields class lips jaw)
  (record [k upper]  1.15 0.9)
  (record [k middle] 1.0  1.0)
  (record [k lower]  0.85 1.05))

(define-const k-average-speech-dial 1.0)
(define-const k-speech-dial-min 0.5)
(define-const k-speech-dial-max 1.6)
(define-const k-oratory-speech-lips 0.15)
(define-const k-oratory-speech-jaw 0.1)
(define-const k-manual-speech-lips -0.1)
(define-const k-manual-speech-jaw 0.0)
(define-const k-temperament-speech-gain 0.4)
(define-const k-female-speech-jaw 0.9)

(define-func speech-class ()
  (bind @nothing ?sc-class)
  (if {@self class-situation ?sc-band}
      (then (bind ?sc-band ?sc-class)))
  ?sc-class)

(define-func speech-class-lips ()
  (bind (speech-class) ?scl-class)
  (flip (table-match speech_style_by_class class ?scl-class lips ?scl-lips) ?scl-lips k-average-speech-dial))

(define-func speech-class-jaw ()
  (bind (speech-class) ?scj-class)
  (flip (table-match speech_style_by_class class ?scj-class jaw ?scj-jaw) ?scj-jaw k-average-speech-dial))

(define-func speech-calling-shift (?oratory ?manual)
  (bind (any {@self job ?}) ?scs-held)
  (bind (flip (is-belief ?scs-held) ?scs-held.target @nothing) ?scs-job)
  (cond (case (not (is-object ?scs-job)) 0.0)
        (case (or (is-a ?scs-job [k performer]) (is-a ?scs-job [k priest]) (is-a ?scs-job [k preacher])
                  (is-a ?scs-job [k lecturer]) (is-a ?scs-job [k professor]) (is-a ?scs-job [k teacher])
                  (is-a ?scs-job [k solicitor]))
              ?oratory)
        (case (or (is-a ?scs-job [k factory-worker]) (is-a ?scs-job [k farmer]) (is-a ?scs-job [k gardener])
                  (is-a ?scs-job [k lamplighter]) (is-a ?scs-job [k vagrant]))
              ?manual)
        (else 0.0)))

(define-func /speech-lips speech-lips (?who)
  (enter-mind ?who)
  (any {@self orderliness ?sl-order=0.5})
  (any {@self politeness ?sl-polite=0.5})
  (any {@self withdrawal ?sl-withdrawn=0.5})
  (bind (clamp (+ (speech-class-lips)
                  (speech-calling-shift k-oratory-speech-lips k-manual-speech-lips)
                  (* k-temperament-speech-gain (+ (- ?sl-order 0.5) (- ?sl-polite 0.5) (- 0.5 ?sl-withdrawn))))
               k-speech-dial-min k-speech-dial-max)
        ?sl-dial)
  (exit-mind)
  ?sl-dial)

(define-func /speech-jaw speech-jaw (?who)
  (attr ?who gender): ?sj-sex
  (enter-mind ?who)
  (any {@self assertiveness ?sj-assert=0.5})
  (any {@self enthusiasm ?sj-enthused=0.5})
  (any {@self withdrawal ?sj-withdrawn=0.5})
  (bind (clamp (* (flip (eq ?sj-sex [k female]) k-female-speech-jaw 1.0)
                  (+ (speech-class-jaw)
                     (speech-calling-shift k-oratory-speech-jaw k-manual-speech-jaw)
                     (* k-temperament-speech-gain (+ (- ?sj-assert 0.5) (- ?sj-enthused 0.5) (- 0.5 ?sj-withdrawn)))))
               k-speech-dial-min k-speech-dial-max)
        ?sj-dial)
  (exit-mind)
  ?sj-dial)

; ----------------------------------------------------------------------------
; THE PRESENTATION WALL - funcs only a presenting host implements.
;
; These four touch the GRYM SCENE: sockets, parenting, renderable flags and the
; TransformComponent. Nothing else in the corpus reaches that far, and no other
; process holds an implementation - msim, mlint, Talkie and mxlog's ontology replay
; all resolve these names to a null eval, which is what forward-declared MEANS. A
; call reaching one of them there is a loud error naming the wall, so every call
; site sits inside an action body under a (presented-lod) guard, which the
; wall-func-outside-action and wall-func-unguarded lint rules enforce.
;
; The Merlin HALF of each of these deeds is authored separately and runs at BOTH
; LODs: the grip edge is a spatial-write, the placement is a spatial-write, and the
; hidden flag is an attr. What crosses here is only the picture of it.
; ----------------------------------------------------------------------------

; (attach-to-socket ?thing ?holder ?socket) - hang ?thing on ?holder's socket and
; make it visible and non-colliding. ?socket is a side-bearing kind ([k left] /
; [k right]) or @nothing for a root attach, which is what stowing wants.
(declare-func attach-to-socket (args ?thing ?holder ?socket))

; (detach-entity ?thing) - take ?thing off whatever socket or parent holds it and
; make it a free, visible, ground-colliding root again. The socket scan is by
; ASSIGNMENT, not by side: a thing may have been stowed on the body or hung on
; either hand.
(declare-func detach-entity (args ?thing))

; (set-renderable ?thing ?on) - the ONE thing that distinguishes stowing (attach to
; the body and HIDE) from grasping (attach to a hand and SHOW). The scene twin of
; the Merlin-side hidden flag both LODs write for perception.
(declare-func set-renderable (args ?thing ?on))

; (place-entity ?thing ?point) - write the GRYM transform, the SECOND of the two
; writes a release needs. Merlin's bounds alone do not stick: the feedback pass
; reads the scene transform every frame for any ungripped prop and writes it back,
; and after a detach that transform still carries the hand-tip pose - so without
; this it would overwrite the point the rule reasoned about.
(declare-func place-entity (args ?thing ?point))

; (steer-facing ?who ?toward) - the picture of (turn ?who ?toward): swing ?who's character
; toward ?toward at the act's (delib-turn-speed ..). Merlin's box is turned by (turn ..)
; beside it.
;
; ?toward is an ENTITY or a POINT. A target the actor himself controls - something in his
; own hand - is resolved through the pre-control snapshot rather than its live pose, or
; the mirror axis would chase the body that carries it.
(declare-func steer-facing (args ?who ?toward))

; (steer-to ?who ?point ?end) - the picture of (move ?who ?point): turn ?who's character toward
; ?point at the act's (delib-turn-speed ..) and translate it while it has ground or wall
; contact, the speed blended with the previous act's on the motor stack so a WALK into a
; RUN ramps with the visual blend, no faster than lets him come onto ?point and stop on ?end, the
; spot his walk ends on, however far along his plan it lies. Merlin's box is moved by (move ..)
; beside it.
; @true iff it translated.
(declare-func steer-to (args ?who ?point ?end))

; (steer-heading ?who) - the PRESENTED movement write along the heading the host put on
; the act - the player's keys, read every frame - at the act's (delib-turn-speed ..),
; translating while it has ground or wall contact. @true iff it translated.
(declare-func steer-heading (args ?who))

; (jump-impulse ?who) - launch ?who off the ground, once. The physics character controller
; owns it, and it only does anything while ?who is standing on something - a man already in
; the air cannot push off. An unpresented man has no ground to push off at all.
(declare-func jump-impulse (args ?who))

; (speak-aloud ?who ?msg) - render ?msg into words in ?who's own voice and SAY it: the
; natural-language pass, the visemes cut from the text, the jaw bone driven off them, the
; subtitle, and the speech-state slot that holds all of it for the utterance's life. A
; question keeps its '?' whatever the composer left off. None of it exists for an
; unpresented speaker - he is HEARD, through the sound entity the act mints at both LODs,
; and not watched.
(declare-func speak-aloud (args ?who ?msg))

; (end-speech ?who) - release the speech-state slot ?who claimed to speak. Must run on
; EVERY end of an utterance, conclusive or not: a slot leaked per interrupted sentence is a
; mouth that stops working after a few dozen talks.
(declare-func end-speech (args ?who))

; (openable-target ?thing) - what the player's aim at ?thing opens or closes: a door-leaf's
; double-door, else ?thing. The host hands it to openable-hint, openable-act and the act.
(define-func /openable-target openable-target (?thing)
  (flip (is-a ?thing [k door-leaf]) (spatial ?thing parent /env) ?thing))

; (openable-in-reach ?thing) - ?thing swings or slides and @self can reach it: the
; precondition OPEN and CLOSE check, asserted here by their proposer, the player's aim.
(define-func openable-in-reach (?thing)
  (and (articulated ?thing)
       (spatial @self can-reach ?thing /env)))

; (openable-hint ?thing) - the word the host shows beside the aim dot for ?thing: Locked for a
; locked door or drawer, Open for a shut one, Close for an ajar one; @false for a thing that
; neither swings nor slides or that @self cannot reach. The host prints it and knows nothing
; of the attrs behind it.
(define-func /openable-hint openable-hint (?thing)
  (cond (case (not (openable-in-reach ?thing)) @false)
        (case (eq (attr ?thing lock-status) [k locked]) "Locked")
        (case (eq (attr ?thing opening-status) [k shut]) "Open")
        (else "Close")))

; (openable-act ?thing) - the act the host starts on ?thing when the player asks: OPEN on a
; shut door or drawer, CLOSE on an ajar one; @false when it is locked, out of reach or opens
; nothing.
(define-func /openable-act openable-act (?thing)
  (cond (case (not (openable-in-reach ?thing)) @false)
        (case (eq (attr ?thing lock-status) [k locked]) @false)
        (case (eq (attr ?thing opening-status) [k shut]) "OPEN")
        (else "CLOSE")))

; ?thing swings or slides: a movable barrier or a drawer.
(define-func articulated (?thing)
  (or (is-a ?thing [k door]) (is-a ?thing [k window]) (is-a ?thing [k drawer])))

; How hard the rain the host shows falls, 0 for none to 1 for the heaviest, by the strength of the
; rain a region holds. A strength no row names shows none.
(define-table rain_presented (fields strength amount)
  (record [k light] 0.3)
  (record [k medium-strength] 0.6)
  (record [k heavy] 1.0))

(define-const k-no-rain-presented 0.0)

; (rain-presented ?who) - how hard the rain the host shows falls where ?who stands: his region's, so
; it rains on a roof over him too and the host leaves the roof to keep it off.
(define-func /rain rain-presented (?who)
  (bind (spatial ?who region /env) ?rp-region)
  (cond (case (not (substantial ?rp-region)) k-no-rain-presented)
        (case (table-match rain_presented strength (attr ?rp-region rain) amount ?rp-amount) ?rp-amount)
        (else k-no-rain-presented)))

(define-const k-no-chill 0.0)

; (rain-chill ?region) and (wind-chill ?region) - the degrees ?region's rain and wind take off its air
; (tables/temperature.mc); none without a region.
(define-func rain-chill (?region)
  (cond (case (not (substantial ?region)) k-no-chill)
        (case (table-match rain_chill strength (attr ?region rain) degrees ?rc-degrees) ?rc-degrees)
        (else k-no-chill)))

(define-func wind-chill (?region)
  (cond (case (not (substantial ?region)) k-no-chill)
        (case (table-match wind_chill strength (attr ?region wind) degrees ?wc-degrees) ?wc-degrees)
        (else k-no-chill)))

; (hour-warmth) - where this hour stands between the day's low and its high; @fail when no row names it.
(define-func hour-warmth ()
  (cond (case (table-match temperature_hour hour (time hour) warmth ?hw-warmth) ?hw-warmth)
        (else @fail)))

; (month-air ?warmth) - the air ?warmth of the way from this month's mean low to its high; @fail when
; no row names the month.
(define-func month-air (?warmth)
  (cond (case (table-match temperature_month month (time month) low ?ma-low high ?ma-high)
              (+ ?ma-low (* (- ?ma-high ?ma-low) ?warmth)))
        (else @fail)))

; (temperature-presented ?who) - the air's temperature where ?who stands, in degrees Celsius, for the
; host to show: the month's mean low and high, the hour's place between them, less what his region's
; rain and wind take.
(define-func /temperature temperature-presented (?who)
  (bind (spatial ?who region /env) ?tp-region)
  (bind (month-air (hour-warmth)) ?tp-air)
  (- (- ?tp-air (rain-chill ?tp-region)) (wind-chill ?tp-region)))

(define-const k-on-road-m 0.0)

; (road-underfoot ?who) - the road, street, lane or row ?who stands on; @nothing off every one.
(define-func road-underfoot (?who)
  (bind @nothing ?ru-road)
  (for-each ?ru-each (env-entities [k way])
    (if (<= (distance ?ru-each ?who) k-on-road-m)
      (then
        (bind ?ru-each ?ru-road)
        (break))))
  ?ru-road)

; (wider-place ?who ?place) - the next place out from ?place that the host names as where ?who is:
; the town he is in, then the land; @nothing past the land.
(define-func wider-place (?who ?place)
  (bind (spatial ?who town /env) ?wd-town)
  (bind (spatial ?who land /env) ?wd-land)
  (cond (case (= ?place ?wd-land) @nothing)
        (case (and (substantial ?wd-town) (not (= ?place ?wd-town))) ?wd-town)
        (else ?wd-land)))

; (whereabouts-presented ?who ?finer) - where the host shows ?who is, one place at a time from the
; finest: the road he stands on, the town he is in, the land. ?finer is the place named before,
; @nothing for the first.
(define-func /whereabouts whereabouts-presented (?who ?finer)
  (bind (road-underfoot ?who) ?wp-road)
  (cond (case (and (not (substantial ?finer)) (substantial ?wp-road)) ?wp-road)
        (else (wider-place ?who ?finer))))

; (stowed-presented ?holder ?after) - what the host shows ?holder carrying, one thing at a time: the next
; ?holder grips after ?after (@nothing for the first), a coin pile aside; @nothing past the last. Asked
; of a man it is what he has stowed about him, of one of his hands what that hand holds.
(define-func /stowed stowed-presented (?holder ?after)
  (bind @nothing ?sp-next)
  (bind (not (substantial ?after)) ?sp-passed)
  (for-each ?sp-thing (spatial ?holder grip /env)
    (if (and ?sp-passed (not (is-a ?sp-thing [k pile])))
        (then (bind ?sp-thing ?sp-next) (break)))
    (if (eq ?sp-thing ?after) (then (bind @true ?sp-passed))))
  ?sp-next)

; ----------------------------------------------------------------------------
; THE PLAYER'S CARRYING. The host's inventory equips a thing the player carries stowed and unequips
; one in his hand through the acts an NPC would run, one at a time, asking these which act comes next;
; it lists his things by asking /stowed of the man and of each hand.
; ----------------------------------------------------------------------------

; (carry-hand ?thing) - the hand of @self gripping ?thing; @nothing while it is stowed about him or
; held by anything else.
(define-func /carry-hand carry-hand (?thing)
  (bind (spatial ?thing gripped-by /env) ?ch-holder)
  (flip (or (eq ?ch-holder (spatial @self left-hand /env)) (eq ?ch-holder (spatial @self right-hand /env)))
        ?ch-holder
        @nothing))

; (carry-arm-act ?thing) - the arm act that holds ?thing out in its hand: a lantern up and forward,
; anything else low and forward.
(define-func /carry-arm-act carry-arm-act (?thing)
  (flip (is-a ?thing [k lantern]) "ARM-HIGH-FORWARD" "ARM-LOW-FORWARD"))

; (hand-held ?hand) - the thing ?hand grips, @nothing while it is empty.
(define-func hand-held (?hand)
  (bind @nothing ?hh-held)
  (for-each ?hh-thing (spatial ?hand grip /env)
    (bind ?hh-thing ?hh-held)
    (break))
  ?hh-held)

; (equip-hand) - the hand @self takes a thing into: the right while it is empty, else the left, whose
; thing he stows first when it has one. World hands, as the host's acts take them.
(define-func equip-hand ()
  (bind (spatial @self right-hand /env) ?eh-right)
  (flip (unsubstantial (hand-held ?eh-right)) ?eh-right (spatial @self left-hand /env)))

; (equip-act ?thing) - the act the host starts next to put ?thing in a hand of @self and hold it out,
; on equip-target with equip-aux: STOW of what the hand it goes into holds, then GRASP, then its
; carry-arm-act once it is in the hand.
(define-func /equip-act equip-act (?thing)
  (bind (carry-hand ?thing) ?ea-hand)
  (bind (hand-held (equip-hand)) ?ea-occupant)
  (cond (case (substantial ?ea-hand) (carry-arm-act ?thing))
        (case (substantial ?ea-occupant) "STOW")
        (else "GRASP")))

(define-func /equip-target equip-target (?thing)
  (bind (carry-hand ?thing) ?et-hand)
  (bind (hand-held (equip-hand)) ?et-occupant)
  (cond (case (substantial ?et-hand) ?et-hand)
        (case (substantial ?et-occupant) ?et-occupant)
        (else ?thing)))

(define-func /equip-aux equip-aux (?thing)
  (bind (equip-hand) ?ex-hand)
  (flip (or (substantial (carry-hand ?thing)) (substantial (hand-held ?ex-hand)))
        @nothing
        ?ex-hand))

; (unequip-act ?thing) - the act that puts ?thing, in a hand of @self, away about him: STOW; @false
; while it is in no hand of his. The host ends its carry-arm-act first.
(define-func /unequip-act unequip-act (?thing)
  (flip (substantial (carry-hand ?thing)) "STOW" @false))

; (introduced ?msg ?label) - what the self-introduction ?msg tells of its speaker's ?label: his name, or
; the job he names with it; @nothing for any other label.
(define-func introduced (?msg ?label)
  (bind (nth k-introduction-name-field ?msg) ?in-named)
  (bind (nth k-introduction-job-field ?msg) ?in-job)
  (cond (case (eq ?label name) (nth k-own-name-whole-field ?in-named))
        (case (and (eq ?label job) (substantial ?in-job)) (nth k-own-job-post-field ?in-job))
        (else @nothing)))

; (answered-player ?speaker ?msg ?label) - the ?label of ?speaker the line ?msg tells the player in answer
; to his own question of it ("what is your name?"); @nothing when it answers no such question.
(define-func answered-player (?speaker ?msg ?label)
  (bind (asked-clause ?msg) ?ap-asked)
  (bind (head (msg-sentences ?msg)) ?ap-said)
  (cond (case (not (is-clause ?ap-asked)) @nothing)
        (case (not (and (eq ?ap-asked.subject ?speaker) (eq ?ap-asked.label ?label))) @nothing)
        (case (is-clause ?ap-said) (flip (eq ?ap-said.label ?label) ?ap-said.target @nothing))
        (else ?ap-said)))

; (said-facts ?said) - the facts ?said, a line or a part of one, asserts, in the order said: a clause itself,
; each item of a list, each part a message or a frame says, a message within it read the same way; a
; question none, and a yes the clause the question it answers asked.
(define-func said-facts (?sf-said)
  (bind [] ?sf-facts)
  (bind @false ?sf-yes)
  (if (matches ?sf-said (msg ?..))
      (then
        (bind (asked-clause ?sf-said) ?sf-asked)
        (if (is-clause ?sf-asked) (then (bind (matches (head (msg-sentences ?sf-said)) @true) ?sf-yes)))))
  (cond (case (is-clause ?sf-said) (bind (concat ?sf-said) ?sf-facts))
        (case (is-list ?sf-said)
              (for-each ?sf-item ?sf-said (bind (concat ?sf-facts (said-facts ?sf-item)) ?sf-facts)))
        (case ?sf-yes (bind (concat ?sf-asked) ?sf-facts))
        (case (or (matches ?sf-said (msg ?..)) (matches ?sf-said (formulaic ?..)))
              (for-each ?sf-part (msg-payload ?sf-said)
                (bind (concat ?sf-facts (said-facts ?sf-part)) ?sf-facts))))
  ?sf-facts)

; (line-facts ?msg ?after) - the next fact the line ?msg, said where the player heard it, asserts after the
; fact ?after, the first for ?after @nothing; @nothing past the last. The host keeps what each tells him.
(define-func /line-facts line-facts (?lf-msg ?lf-after)
  (bind @nothing ?lf-next)
  (bind (not (substantial ?lf-after)) ?lf-passed)
  (for-each ?lf-fact (said-facts ?lf-msg)
    (if ?lf-passed (then (bind ?lf-fact ?lf-next) (break)))
    (if (eq ?lf-fact ?lf-after) (then (bind @true ?lf-passed))))
  ?lf-next)

; (told-player ?speaker ?msg ?label) - what the line ?msg ?speaker said where the player heard it tells
; him of ?speaker's ?label: his name or job as he introduces himself, or what he answers the player
; asked of it. The host keeps what the player learns, and shows nothing of a man he has not learned.
(define-func /told-player told-player (?speaker ?msg ?label)
  (cond (case (matches ?msg (formulaic self-introduction ?..)) (introduced ?msg ?label))
        (else (answered-player ?speaker ?msg ?label))))
