; ----------------------------------------------------------------------------
; Others' prudence (per-observer): @self bands a man he has seen gamble by the games he saw him play over the days
; @self lived (funcs/prudence.mc), as sobriety is banded by the drinks seen taken. Gambling alone judges it.
; ----------------------------------------------------------------------------

(think classify-others-prudence
  ; Monthly: a man seen at the tables every week is judged on the quarter, not on each game.
  (cooldown 1 m try-once)
  (role ?other {?other PLAY-GAME /ever} (neq ?other @self)
    (effects
      (mint-band-about {?other prudence} (what-prudence ?other)
        good 0.66 fair 0.33 lax -1))))
