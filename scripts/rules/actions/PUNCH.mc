; ----------------------------------------------------------------------------
; PUNCH - one fist blow at ?foe, NON-LETHAL: a landed punch bruises the head and knocks
; the foe out, a graze bruises the torso, and either hurts. Witnesses see it; the
; violent-to theme and harm construal are what appraisal and the defender's counter-fight
; read. Blame is runtime (appraisal.cc suppresses wrong-act for a blow that answers a
; violent act on its own actor), never on the blow.
; ----------------------------------------------------------------------------

(action {@self PUNCH ?foe}:?PUNCH
  (flags happening)
  (motor body-motor)
  (track-skill-level martial)
  (theme violent-to) (construed-act harm-act) (contradicts safety) (duration (seconds 1 min))
  (effects
    (switch (land-blow)
      (on hit   (yield-evidence ?foe head bruise)
                (inflict-pain ?foe k-punch-hit-pain)
                (set-attr ?foe awareness unconscious))
      (on graze (yield-evidence ?foe torso bruise)
                (inflict-pain ?foe k-punch-graze-pain)))
    (set-outcome ?PUNCH /succ)))

(define-const k-punch-graze-pain 0.3)
