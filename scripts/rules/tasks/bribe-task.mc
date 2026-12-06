; ----------------------------------------------------------------------------
; bribe ?victim - buy the victim's silence with cash: pay him the price the briber names, by the class
; he holds the victim to be of (price-to, funcs/money.mc). The ended
; {@self bribe ?victim} belief IS the deed memory; the crime row records it. The money turned down,
; or a dead victim -> abandon.
; ----------------------------------------------------------------------------


(task {@self bribe ?victim}:?bribe
  (belief-timeout 30 min)
  (flags conversation)
  (track-skill-level [k illicit])
  (tar [k human] @object)
  (aux ?)
  (flags reportable-crime)
  (and
    (try
      (when (and -{?victim condition [k dead]}
                 -{@self bribe ?victim /succ /ever}))
      (effects
        (bind (price-to k-bribe-coins ?victim) ?price)
        (maintain-proposal {@self pay ?victim <a-coin-pile ?price>})))
    (try
      (belief {@self pay ?victim ? /succ /caused_by ?bribe}
        (effects
          (record-crime @self ?victim offer_bribe bribe @u @u)
          (set-outcome ?bribe /succ))))
    (try
      (belief {@self give ? ?victim /fail /caused_by ?bribe}
        (effects (set-outcome ?bribe /fail))))
    (try
      (role ?victim {?victim condition [k dead]}
        (effects (set-outcome ?bribe /fail))))))

; k-bribe-coins: the coins a briber offers a victim of the lower class. Tunable.
(define-const k-bribe-coins 5)
