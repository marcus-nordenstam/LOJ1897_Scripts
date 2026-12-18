; ----------------------------------------------------------------------------
; obligation-burial - a priest who learns of an unburied death owes the dead man his burial,
; owed by his office, and with it word of the death to those close to the dead
; (reflexes/death-news-reflex.mc); learning the body buried, by his own rite or another's, discharges the
; burial.
; ----------------------------------------------------------------------------

(reflex {?corpse condition dead}:?death
  (lint-waive reflex-duplicate-pattern)
  (role ?office ^priest {@self job ?office}:?job
    (when (and {?corpse internment unburied}
               (none {@self obligation {@self bury ?corpse} ?corpse})))
    (effects
      (begin-belief {@self obligation {@self bury ?corpse} ?corpse /(caused_by ?job)})
      (owe-death-news ?corpse ?death ?job))))

(reflex {?corpse internment buried}
  (when {@self obligation {@self bury ?corpse} ?corpse})
  (effects (end-belief {@self obligation {@self bury ?corpse} ?corpse})))
