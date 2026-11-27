; ----------------------------------------------------------------------------
; Others' sobriety (per-observer): @self bands a man he has seen drink by the alcoholic drinks he
; saw him take over the days @self lived (funcs/sobriety.mc), in @self's own pool. Drinking alone
; judges it.
; ----------------------------------------------------------------------------

(think classify-others-sobriety
  ; Monthly: a man seen drinking every night is judged on the quarter, not on each glass.
  (cooldown 1 m try-once)
  (role ?other {?other DRINK ? /ever} (neq ?other @self)
    (effects
      (mint-band-about {?other sobriety} (what-sobriety ?other)
        [k good] 0.66 [k fair] 0.33 [k lax] -1))))
