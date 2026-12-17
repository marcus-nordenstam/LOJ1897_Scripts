; ----------------------------------------------------------------------------
; learn-of-death (think) - the KEYSTONE of the no-telepathy death chain.
;
; Knowledge is PULLED, never pushed. propagate-death's kin-notification sweep is
; PURGED (it minted {dead condition dead} into every relative's mind by a
; /their-mind director walk - the telepathy batch-3 ruling 4 targets). Instead,
; each mind learns of a death only through a REAL channel - perceiving the corpse
; (condition is (per obs)(auto-percept), so a co-present witness internalizes
; {?x condition dead} on sight), being told, or reading it. Every channel mints
; the same {?x condition dead}, so this rung is channel-agnostic.
;
; It owns the BELIEFS consequence ONLY: for every person @self now believes dead,
; end @self's stale PRESENT-TENSE beliefs about them (their job, whereabouts,
; membership, his face and looks ...) - the ended beliefs stay as episodic /past history, as a
; look at his body takes them, past (Merlin env/sensors) - keeping the standing body-state
; (condition dead + internment, outlives-destruction in ontology/attrs.mon - the dead-and-unburied pair
; that drives the convey / bury duty chains) and what @self feels about him - his emotions (grief is
; felt for the dead, reflexes/reactions-reflex.mc) and his affect, the stance bands (love, wish-ill,
; like, dread ..), facts about him rather than about the dead man's life. A
; STANDING INVARIANT, not fire-once: hearsay arriving years later flips within a
; month (the sim's native resolution). end-beliefs-about is idempotent - an
; already-cleaned picture is a no-op walk - so re-firing is cheap. Goal retirement
; is NOT here: each person-targeted chain owns its own dead-twin (fight_concluded /
; kill_concluded / ...), so post-mortem DUTY goals (convey / bury / attend) survive.
;
; Consequence, accepted as the model: an absentee (never perceived the corpse,
; never told) keeps stale beliefs - a modeled fact about them, not a leak. The
; kin-death-awareness that propagate-death pushed telepathically now travels by
; witness-chains until Phase B's news chain lands.
; ----------------------------------------------------------------------------


(think learn-of-death
  (cooldown 1 m try-once)

  ; Enumerating role: every person @self believes dead, however @self learned it.
  (role ?x {?x condition dead}

    (effects
      (end-beliefs-about ?x [/exclude emotion|like|adore|dislike|detest|admire|revere|disdain|despise|trust|rely|distrust|mistrust|fancy|desire|crave|wary|dread|terror|cherish|love|begrudge|wish-ill]))))
