; ----------------------------------------------------------------------------
; SHOOT - one shot at ?foe, LETHAL: a landed shot through the head kills, a graze wounds
; the hand and may still kill k-blow-succumb-prob, and either hurts. Witnesses see it;
; blame is runtime, never on the shot.
; ----------------------------------------------------------------------------

(action {@self SHOOT ?foe}:?SHOOT
  (motor body-motor)
  (track-skill-level martial)
  (theme violent-to) (construed-act harm-act) (contradicts safety) (duration (seconds 1 min))
  (effects
    (switch (land-blow)
      (on hit   (yield-evidence ?foe head puncture-wound)
                (inflict-pain ?foe k-shot-hit-pain)
                (kill-blow ?foe shoot ?SHOOT.label))
      (on graze (yield-evidence ?foe right-hand puncture-wound)
                (inflict-pain ?foe k-shot-graze-pain)
                (if (chance k-blow-succumb-prob) (then (kill-blow ?foe shoot ?SHOOT.label)))))
    (set-outcome ?SHOOT /succ)))

(define-const k-shot-hit-pain 1.0)

(define-const k-shot-graze-pain 0.8)
