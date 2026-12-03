; ----------------------------------------------------------------------------
; bury ?corpse - the priest's rite over a body: walk to the nearest church he knows while the
; body is out of his reach (bodies are carried to a church, convey-corpse), BURY it once it is
; within reach, then tell whoever is present that the interment is done. BURY tells him the
; body is buried, which discharges his obligation (reflexes/obligation-burial.mc).
; ----------------------------------------------------------------------------

(task {@self bury ?corpse}:?bury
  (exclusive-group pursuit)
  (belief-timeout 2 h)
  (tar [k human] @object)
  (and
    (try
      (belief (not (spatial @self can-reach ?corpse))
                  -{@self BURY ?corpse /succ /caused_by ?bury}
        (role ?church [k church-building] (select (score (near @self ?church)) (policy roulette unknown-last))
          (effects (maintain-proposal {@self enter-building ?church})))))
    (try
      (belief (spatial @self can-reach ?corpse)
                  -{@self BURY ?corpse /succ /caused_by ?bury}
        (effects (maintain-proposal {@self BURY ?corpse}))))
    (try
      (belief {@self BURY ?corpse /succ /caused_by ?bury}
                  -{@self SAY (msg ? {?corpse internment [k buried]}) /succ /caused_by ?bury}
        (effects (maintain-intent {@self intent {@self SAY (msg /utterable [] {?corpse internment [k buried]}) _}}))))
    (try
      (belief {@self SAY (msg ? {?corpse internment [k buried]}) /succ /caused_by ?bury}
        (effects (set-outcome ?bury /succ))))))
