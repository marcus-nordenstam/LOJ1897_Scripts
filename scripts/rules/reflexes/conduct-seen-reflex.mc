; ----------------------------------------------------------------------------
; conduct-seen - @self judges another man's conduct when he sees it: the worship, the drink or the game
; he witnesses bands that man's piety, sobriety or prudence in @self's own pool from all @self has seen
; of it (funcs/sobriety.mc, funcs/prudence.mc, (evidence ..)). The impression stands until he sees him
; at it again. A man never seen at it holds no band.
; ----------------------------------------------------------------------------

(reflex {?other WORSHIP /ever}
  (on born)
  (answer half-hourly)
  (belief (neq ?other @self))
  (effects
    (mint-band-about {?other piety} (evidence ?other WORSHIP 6 6)
      devout 0.55 observant 0.15 secular -1)))

(reflex {?other DRINK ? /ever}
  (on born)
  (answer half-hourly)
  (lint-waive reflex-duplicate-pattern)
  (belief (neq ?other @self))
  (effects
    (mint-band-about {?other sobriety} (what-sobriety ?other)
      good 0.66 fair 0.33 lax -1)))

(reflex {?other PLAY-GAME /ever}
  (on born)
  (answer half-hourly)
  (belief (neq ?other @self))
  (effects
    (mint-band-about {?other prudence} (what-prudence ?other)
      good 0.66 fair 0.33 lax -1)))
