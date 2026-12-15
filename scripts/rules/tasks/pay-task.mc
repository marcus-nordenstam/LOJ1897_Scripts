; ----------------------------------------------------------------------------
; pay ?payee ?amount - give ?payee a coin pile the description ?amount (<a-coin-pile ..>) describes:
; one @self holds, else one counted out of the carrying-cash-pile (unpocket-coins). The payment is said
; from the start - "Your money", the opening of the hail that stops him, or said in the talk the two are
; in - while the coins are counted out (funcs/exchange.mc). The payment is
; caused by what it settles. Witnessed (obs): the payee sees it paid, never what it counted out; he
; counts that himself (thinks/terms-think.mc). The give failing fails it (the engine's own bottom-up end),
; and so do the hail its payment opened failing and the man not being found.
; ----------------------------------------------------------------------------

(task {@self pay ?payee ?amount}:?pay
  (belief-timeout 5 min)
  (tar [k human] @object)
  (aux ?)
  (obs)
  (failure-cond (substantial (any {?payee condition [k dead]})))
  (cease (clear-offer ?pay ?payee))
  (and
    (try
      (when (and -{?payee condition [k dead]}
                 (unsubstantial (offer-said ?payee ?pay))))
      (effects
        (bind (offer-phrase ?pay) ?offer)
        (maintain-intent {@self intent {@self SAY (formulaic /opener ?offer) ?payee}})))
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
        (effects (set-outcome ?pay /succ))))
    (try
      (belief {@self hail ?payee /fail /caused_by ?pay}
        (effects (set-outcome ?pay /fail))))
    (try
      (belief {@self go-to ?payee ? /fail /caused_by ?pay}
        (effects (set-outcome ?pay /fail))))))
