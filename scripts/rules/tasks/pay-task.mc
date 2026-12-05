; ----------------------------------------------------------------------------
; pay ?payee ?amount - give ?payee a coin pile the description ?amount (<a-coin-pile ..>) describes:
; one @self holds, else one counted out of the carrying-cash-pile (unpocket-coins). The payment is
; caused by what it settles. Witnessed (obs): the payee sees it paid, never what it counted out; he
; counts that himself (thinks/terms-think.mc). The give failing fails it (the engine's own bottom-up end).
; ----------------------------------------------------------------------------

(task {@self pay ?payee ?amount}:?pay
  (belief-timeout 5 min)
  (tar [k human] @object)
  (aux ?)
  (obs)
  (failure-cond (substantial (any {?payee condition [k dead]})))
  (and
    (try
      (role ?counted [k pile] {?counted content-kind [k coin]}
                     (or (= (spatial ?counted held-by) @self)
                         (substantial (any {@self give ?counted ?payee})))
                     (select (policy first-match))
        (when (and -{?payee condition [k dead]}
                   (matches ?counted ?amount)))
        (effects (maintain-proposal {@self give ?counted ?payee}))))
    (try
      (role -?coins [k pile] {?coins content-kind [k coin]} (= (spatial ?coins held-by) @self) (matches ?coins ?amount))
      (when (and -{?payee condition [k dead]}
                 (none {@self give ? ?payee})))
      (effects (maintain-proposal {@self unpocket-coins (described-count ?amount)})))
    (try
      (belief {@self give ? ?payee /succ /caused_by ?pay}
        (effects (set-outcome ?pay /succ))))))
