; ----------------------------------------------------------------------------
; convey-corpse - a grown, decent man who has seen a body not yet buried resolves to carry it
; to a church, where a co-present priest perceives it (BURY): the corpse in the church is the
; "bury me" marker, no tell and no cross-mind write. He lets the coroner's month pass first, as the
; burial does (drivers/bury-driver.mc), and holds to it until the body is
; delivered (his CONVEY memory drops it from the cast) or the death is months old. While he
; knows no church he searches for one - the task assumes one.
; ----------------------------------------------------------------------------

; The corpse is cast off the ongoing {?corpse condition dead} belief alone: learning a death
; end-dates the observer's {?corpse isa human} belief.
(driver want-convey-driver
  (belief {@self politeness ?politeness}
              {@self age-band youth|young-adult|middle-aged|mature|elderly}
    (role ?corpse <dead ?corpse>
                  {?corpse internment unburied}
                  -{@self CONVEY ?corpse /past}
                  (select (score (month-number (learned-at {?corpse condition dead}))) (policy argmin))
      (belief (observed ?corpse)
              (>= ?politeness 0.3))
      (bind (learned-at {?corpse condition dead}) ?learned)
      (when (and (>= (months-since ?learned) 1) (< (months-since ?learned) 6)))
      (declare-utility want (* 10.0 ?politeness 85.0))
      (stable-or
        (try
          (role -?church ^church-building)
          (belief -{@self find-building church-building ? /fail})
          (effects (maintain-proposal {@self find-building church-building (current-exterior @self)})))
        (try
          (role ?church ^church-building (select (policy first-match))
            (effects (maintain-proposal {@self convey-corpse ?corpse}))))))))
