; ----------------------------------------------------------------------------
; Conduct bands (per-observer repute layer, OTHER side). Bands a tracked person's
; conduct dimensions into {?other <dim> [k conduct-level ...]} beliefs in @self's OWN
; pool (via mint-band-about - never entering ?other's mind), abduced from the character
; impressions @self has formed by witnessing ?other's acts (abduction v2). Only NEGATIVE
; evidence exists (the dark-tetrad impressions), so a dim @self has heard ill of drops to
; `lax`; a dim it has no evidence for is simply not minted and reads `fair` in the fold
; (unknown -> benefit of the doubt). So an observer thinks worse of someone only as it
; witnesses bad character - reputation rests on evidence and is non-uniform.
;
; Mapping: callous / selfish (psychopathy / narcissism) -> lax honesty + generosity.
; diligence has no abduced impression, so it is never banded down for others (always reads
; fair); sobriety is judged by drinking alone (classify-others-sobriety). The self side
; (classify-self-conduct) bands @self's OWN dims. The (or ... held-lax) role input keeps the
; rule eligible so a band can toggle back OFF if the impression is forgotten.
; ----------------------------------------------------------------------------

(think classify-others-conduct
  ; Per-observer: re-bands a tracked ?other from the impressions @self holds of them (impression /
  ; the held-lax bands). The mint-band hysteresis makes a same-band value a no-op.
  (rng-stream behaviour)

  (role ?other (or {?other impression ?}
                   {?other honesty|generosity [k lax]})

    (effects
      (mint-band-about {?other honesty}
        (clamp (+ (prob {?other impression [k callous]})
                  (prob {?other impression [k selfish]})) 0.0 1.0)
        [k lax] 0.5)
      (mint-band-about {?other generosity}
        (clamp (+ (prob {?other impression [k callous]})
                  (prob {?other impression [k selfish]})) 0.0 1.0)
        [k lax] 0.5))))
