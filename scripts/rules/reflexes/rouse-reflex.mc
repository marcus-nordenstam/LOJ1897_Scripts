; ----------------------------------------------------------------------------
; rouse (reflex, physiological) - the body rouses to what it feels. These fire even in an
; oblivious mind - the only reflexes that do - and (rouse) ends the act that took the mind
; (sleep) and rouses it; the deliberation at that same instant decides whether he stays up.
; ----------------------------------------------------------------------------


(reflex {@self pain ?p}
  (physiological)
  (belief (>= ?p k-rousing-pain))
  (effects (rouse)))
