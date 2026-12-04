; ----------------------------------------------------------------------------
; bribe ?victim - buy the victim's silence with cash: pay him k-bribe-coins. The ended
; {@self bribe ?victim} belief IS the deed memory; the crime row records it. A dead victim ->
; abandon.
; ----------------------------------------------------------------------------


(task {@self bribe ?victim}:?bribe
  (belief-timeout 30 min)
  (track-skill-level [k illicit])
  (tar [k human] @object)
  (aux ?)
  (flags reportable-crime)
  (and
    (try
      (when (and -{?victim condition [k dead]}
                 -{@self bribe ?victim /succ /ever}))
      (effects (maintain-proposal {@self pay ?victim k-bribe-coins})))
    (try
      (belief {@self pay ?victim ? /succ /caused_by ?bribe}
        (effects
          (record-crime @self ?victim offer_bribe bribe @u @u)
          (set-outcome ?bribe /succ))))
    (try
      (role ?victim {?victim condition [k dead]}
        (effects (set-outcome ?bribe /fail))))))

; k-bribe-coins: the coins a briber counts out of his carrying-cash-pile for his victim. Tunable.
(define-const k-bribe-coins 5)
