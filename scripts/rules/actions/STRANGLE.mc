; ----------------------------------------------------------------------------
; STRANGLE - one strangling grip on ?foe, LETHAL: a landed grip kills and leaves a ligature
; mark, a slipped one bruises the throat and may still kill k-blow-succumb-prob, and
; either hurts. Witnesses see it; blame is runtime, never on the grip.
; ----------------------------------------------------------------------------

(action {@self STRANGLE ?foe}:?STRANGLE
  (motor body-motor)
  (track-skill-level [k martial])
  (theme violent-to) (construed-act harm-act) (contradicts safety) (duration (seconds 1 min))
  (effects
    (switch (land-blow)
      (on hit   (yield-evidence ?foe [k head] [k ligature-mark])
                (inflict-pain ?foe k-strangle-hit-pain)
                (kill-blow ?foe strangle [k suffocation]))
      (on graze (yield-evidence ?foe [k head] [k bruise])
                (inflict-pain ?foe k-strangle-graze-pain)
                (if (chance k-blow-succumb-prob) (then (kill-blow ?foe strangle [k suffocation])))))
    (set-outcome ?STRANGLE /succ)))

(define-const k-strangle-hit-pain 1.0)

(define-const k-strangle-graze-pain 0.5)
