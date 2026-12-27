; ----------------------------------------------------------------------------
; Background old-age mortality. PER-NPC: a death happens to a specific person
; when their time has come - it is NOT a world rule. So @self is bound to each
; living NPC and rolls that NPC's own monthly mortality. No role casting - @self
; IS the subject.
;
; (die @self) only MARKS the NPC dead (writes condition=dead); the
; corpse is destroyed later by the zero-role burial sweep. propagate-death runs
; first (it needs @self's living relations to still resolve).
; ----------------------------------------------------------------------------

; mortality_by_age is auto-loaded from tables/.

(driver mortality-old-age-driver
  ; PER-NPC: fires once a month for each living NPC (self_actor = @self).
  ; The per-age (when (chance ?per-month)) IS the rate; the monthly cooldown is the cadence. The
  ; roll is made once, so the DIE it proposes holds until it is done.
  (cooldown 1 m try-once)
  (rng-stream deaths)

  (belief {@self age ?age}

    (bind ?per-year (cond
                      (case (< ?age 15) 0.006)
                      (case (< ?age 40) 0.005)
                      (case (< ?age 55) 0.010)
                      (case (< ?age 65) 0.022)
                      (case (< ?age 75) 0.050)
                      (case (< ?age 85) 0.110)
                      (case (< ?age 95) 0.220)
                      (else 1.000)))
    (bind ?per-month (/ ?per-year 12.0))

    (when (>= ?age 15))
    (chance ?per-month)

    (declare-utility survival)
    (effects (maintain-proposal {@self DIE old-age}))
))
