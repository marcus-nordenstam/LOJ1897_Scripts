; ----------------------------------------------------------------------------
; convey-corpse ?corpse - carry the body to a church @self knows and lay it down there
; (CONVEY). Fails when he learns it was buried first.
; ----------------------------------------------------------------------------

(task {@self convey-corpse ?corpse}:?convey-corpse
  (flags happening)
  (belief-timeout 1 h)
  (tar ?)
  (and
    (try
      (role ?church ^church-building (select (score (near @self ?church)) (policy roulette unknown-last))
        (belief (not (is-a (spatial @self building) church-building)))
        (effects (maintain-proposal {@self enter-building ?church}))))
    (try
      (belief (is-a (spatial @self building) church-building))
      (effects (maintain-proposal {@self CONVEY ?corpse})))
    (try
      (belief {@self CONVEY ?corpse /succ /(caused-by ?convey-corpse)}
        (effects (set-outcome ?convey-corpse /succ))))
    (try
      (role ?corpse {?corpse internment buried}
        (effects (set-outcome ?convey-corpse /fail))))))
