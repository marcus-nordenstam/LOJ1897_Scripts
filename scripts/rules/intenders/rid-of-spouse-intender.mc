; ----------------------------------------------------------------------------
; rid-of-spouse.mc - instrumental homicide genesis: rid of a hated/abusive spouse.
;
; A cold instrumental branch of the affair-homicide family (siblings:
; crime-of-passion.mc, betrayal-kill.mc, clear_marriage.mc). An actor kills their
; spouse out of standing HATRED or ABUSE - to live in peace - independent of any
; lover, amplified by the spouse's ESTATE (the widow's portion pays for the
; childless) and by an UNMARRIAGEABLE lover waiting (the affair carries on into
; widowhood). A festering standing state, not a fresh grievance, so it carries its
; OWN misery gate (no rage gate).
;
; PURE .mc. The selection that run_generative_rid_of_spouse dispatched is spelled
; out here over composable ops:
;   - (role ?spouse ...) binds the actor's spouse;
;   - (when ...) is the misery gate (deep negative warmth - the detest band <= -2 -
;     OR the spouse's assault record against the actor) plus the propensity roll
;     (misery * (0.5+psychopathy) * disinhibition * (1-compassion) *
;     (1 + spouse-wealth) * unmarriageable-lover-mult, at the 0.02 base rate);
;   - (effects ...) mints the intent {@self intent kill <spouse>} /caused_by-pinned to the
;     held detest / dislike belief - READ, never re-minted, so the intent fades as the
;     reason does ("kill <spouse> <- {@self detest <spouse>}"). The intent ends when the
;     spouse dies and latches the one-time impulse so it is not re-rolled.
; pursue-kill (drivers/kill-driver.mc) carries it out.
;
; Kept rare by design (the misery gate + base rate). To A/B, rename / remove this
; file (runtime-loaded; no rebuild).
; ----------------------------------------------------------------------------


(intender rid-of-spouse
  (cooldown 1 m try-once)
  (rng-stream perpetration)

  (belief {@self compassion ?compassion}
              {@self psychopathy ?psychopathy}
              {@self inhibition ?inhibition} 
              {@self age-band [k young-adult|middle-aged|mature|elderly]}
    (role ?spouse {?spouse isa [k human], condition [k alive]} {@self spouse ?spouse} {?spouse wealth ?spouse-wealth}
                  {@self detest|dislike ?spouse}:?spouse_bond
                  (select (policy first-match))

      ; Misery gate (deep hatred OR abuse) + propensity. misery counts the two:
      ; hated = warmth band toward the spouse <= -2 (the detest band); abused = the
      ; spouse holds an assault record against the actor. propensity = misery *
      ; (0.5 + psychopathy) * (1 - inhibition) * (1 - compassion) * (1 + spouse-wealth).
      (when (and (or (<= (stance-band ?spouse [k warmth]) k-detest-warmth-max)
                     {?spouse (theme-labels violent-to) @self /ever})
                 (latch-eval (chance
                       (* (crime-scale) 0.02
                          (* (+ (flip (<= (stance-band ?spouse [k warmth]) k-detest-warmth-max) 1.0 0.0)
                                (flip {?spouse (theme-labels violent-to) @self /ever} 1.0 0.0))
                             (* (+ 0.5 ?psychopathy)
                                (* (- 1.0 ?inhibition)
                                   (* (- 1.0 ?compassion)
                                      (+ 1.0 ?spouse-wealth))))))))))

      (declare-utility want)
      (effects
        (maintain-intent {@self intent {@self kill ?spouse}} /caused_by ?spouse_bond)))))

; The warmth at or below which the self detests someone.
(define-const k-detest-warmth-max -2.0)
