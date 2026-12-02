; ----------------------------------------------------------------------------
; crush-forms (think). A romantic-openness NPC develops a directed
; infatuation toward someone they have met. Feeds the one-sided attraction scalar
; (the `fancy` verb-state belief) - read downstream by appraise_obsession (the
; emotion-driven deliberation branch), by the courtship machinery (love-match /
; court read `fancy`), and by opportunity rules that gate on standing
; infatuation.
;
; A mental change (a new attraction), so think. Fired by the per-NPC emergent
; pass MONTHLY. RELATIONAL, gated on personally-knows: a crush forms on someone
; the actor has actually met (the acquaintance ties the talk / friendship
; chains seed), NOT on whoever shares a room - a SPECIFIC attracted pair rarely
; coincides physically by chance, so courtship FORMATION is keyed on the social
; tie, not co-presence (the settled reversion; a place-based "spark at a venue"
; form is a future refinement).
;
; Actor gates on the (openness x enthusiasm x compassion) trait product (people
; open to new feeling, outgoing, and warm) AND no current desire / lover / spouse
; (single people develop crushes; the already-attached don't refresh). The
; not-already-infatuated gate is implicit in the not-desire filter - a person
; deep in a crush (at the `desire` band) skips. Victim binds via personally-knows
; plus opposite-sex, non-kin and an age-band check.
; ----------------------------------------------------------------------------


(think crush-forms
  (cooldown 1 m try-once)
  (rng-stream incidents)

  ;; @self - a romantically-open single, not already deep in a crush. The trait
  ;; chance (openness x enthusiasm x compassion) gates the receptive crush in
  ;; (when ...) below - a non-belief filter, so it never sits in the role.
  (belief {@self openness ?openness}
              {@self enthusiasm ?enthusiasm}
              {@self compassion ?compassion}
              {@self age-band [k youth|young-adult|middle-aged]}
              -{@self desire ?}
              -{@self lover ?}
              -{@self spouse ?}
              {@self age-band ?peer_band}
    (role ?victim {?victim isa [k human], condition [k alive]}
                  {?victim age-band [k youth|young-adult|middle-aged|mature|elderly]}
                  ; the crush forms on someone @self has actually met.
                  {@self (labels-named-under [k acquaintance-ties]) ?victim /ever}
                  ; No incestuous crush (kin cross-pair believes-macro).
                  (none {@self (labels-under [k kin-group]) ?victim})
                  ; Opposite-sex: @self's belief that ?victim's PERCEIVED gender
                  ; differs from his own (visible-on-sight -> cacheable).
                  -{?victim gender (any {@self gender}).target}
                  ; Similar age: @self's band is within ?victim's perceived age-span
                  ; (+/-1 band). @self's band is bound in the @self role above - an
                  ; inline (any {@self age-band}).target does NOT resolve against the
                  ; plural age-span belief, so the band must be a bound variable.
                  {?victim age-span ?peer_band}
                  ; One of them, drawn - the crush is rolled once per NPC per month, not once per
                  ; acquaintance.
                  (select (score 1) (policy roulette))

      ; The trait chance (openness x enthusiasm x compassion) is a non-belief filter,
      ; rolled once per NPC per month in (when) rather than as a role criterion.
      (when (latch-eval (chance (* 0.30
                                   ?openness
                                   ?enthusiasm
                                   ?compassion))))

      (effects
        ; A crush is a strong directed pull: one fire crosses the `fancy` band courtship reads.
        (feel-stance ?victim attraction 2.5)
        ))))
