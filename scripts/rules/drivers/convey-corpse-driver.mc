; ----------------------------------------------------------------------------
; convey-corpse - the bearer of a body (thinks/become-bearer-think.mc) carries it to a church, where a priest
; who sees it owes it burial (reflexes/obligation-burial-reflex.mc). He lets the coroner's month pass
; first, as the burial does (drivers/bury-driver.mc), and gives up once the death is months old. While he
; knows no church he searches for one: the task assumes one.
; ----------------------------------------------------------------------------

; The corpse is cast off the ongoing {?corpse condition dead} belief alone: learning a death
; end-dates the observer's {?corpse isa human} belief.
(driver convey-corpse-driver
  (role ?corpse <dead ?corpse>
                <unburied ?corpse>
                -{@self CONVEY ?corpse /past}
                (eq (bb-public-read ?corpse bbk-bearer) @self)
                (select (score (month-number (learned-at {?corpse condition dead}))) (policy argmin))
    (bind (learned-at {?corpse condition dead}) ?learned)
    (when (and (>= (months-since ?learned) 1) (< (months-since ?learned) 6)))
    (declare-utility obligation)
    (stable-or
      (try
        (role -?church ^church-building)
        (belief -{@self find-building church-building ? /fail})
        (effects (maintain-proposal {@self find-building church-building (current-exterior @self)})))
      (try
        (role ?church ^church-building (select (policy first-match))
          (effects (maintain-proposal {@self convey-corpse ?corpse} /quit-trying-on-fail)))))))
