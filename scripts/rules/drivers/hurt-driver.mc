; ----------------------------------------------------------------------------
; bonded-incident-assault-driver (think). An organic source of harm-act + wrong-act
; anchors: @self turns violent on a known acquaintance. The assault disposition is
; rolled ONCE per NPC - the dark-tetrad product (volatility x
; psychopathy x sadism x low-politeness) with intoxication amplifying. The product
; is structurally tiny in a modal population (0.5^4 ~ 0.06), so the modal NPC
; almost never assaults; only the high-tetrad, intoxicated minority does.
;
; A mental change (the harm anchor + witness copies land), so think, per
; NPC. RELATIONAL: the victim is a personally-known
; acquaintance (a co-present "brawl at a venue" form awaits the venue chain - see
; public_incident_assault for the stranger case). The dark-tetrad chance rolls
; ONCE per NPC (the old C++ dispatcher rolled it per-actor for
; exactly this reason: a per-victim re-roll inflated the rate by the pool size).
;
; NOTE: the exact base rate / intoxication-amplifier shape is RECONSTRUCTED from
; the design notes (the original gate lived in the retired run_social_incidents
; C++ dispatcher) - a tuning knob to validate against the crime/incident volume.
; ----------------------------------------------------------------------------


(driver bonded-incident-assault-driver
  (cooldown 1 m try-once)
  (rng-stream incidents)

  ; @self is any human; the dark-tetrad assault disposition that rolls once
  ; per NPC now lives in the (when ...) gate below (a non-belief chance read
  ; cannot live on the role under the belief-purity invariant).
  (belief {@self volatility ?volatility}
              {@self psychopathy ?psychopathy}
              {@self sadism ?sadism}
              {@self politeness ?politeness}
    (role ?victim {?victim isa [k human], condition [k alive]}
                  {@self (labels-named-under [k acquaintance-ties]) ?victim /ever}
                  (select (score 1) (policy roulette))

      ; Dark-tetrad assault disposition, rolled once per NPC (not a @self role
      ; filter): volatility x psychopathy x sadism x (1 - politeness), amplified by
      ; intoxication (the 0.3 sober floor + 0.7*intox keeps the amplifier in
      ; [0.3, 1.0] so the whole product stays <= 1 - sober high-tetrad actors still
      ; occasionally fire, drunk ones much more).
      (when (poll {@self intoxication ?intoxication}
                  (latch-eval (chance (* (crime-scale)
                                         ?volatility
                                         ?psychopathy
                                         ?sadism
                                         (- 1.0 ?politeness)
                                         (+ 0.3 (* 0.7 ?intoxication)))))))

      (declare-utility want)
      (effects
        ; A DRIVER (no incident-anchor): propose the hurt task, which reaches the victim and
        ; PUNCHes them. The PUNCH is a seen violent action - co-present bystanders perceive it
        ; and their appraisal/classifiers fire naturally (the record IS the ended act-belief;
        ; blame is runtime, since the blow traces to no violence against @self).
        (maintain-proposal {@self hurt ?victim})))))
