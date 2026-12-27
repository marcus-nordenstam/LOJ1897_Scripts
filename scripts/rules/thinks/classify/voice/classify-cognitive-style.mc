; ----------------------------------------------------------------------------
; cognitive-style (classifier). How a man thinks, the strongest single determinant of how much he
; volunteers and in what words: the strongest of six composites of his traits' deviations from
; the mean (mint-argmax), each weighted as written here. His traits never change, so it fires once.
; ----------------------------------------------------------------------------

(think classify-cognitive-style
  (belief {@self intellect ?intellect}
          {@self openness ?openness}
          {@self orderliness ?orderliness}
          {@self enthusiasm ?enthusiasm}
          {@self assertiveness ?assertiveness}
          {@self volatility ?volatility}
          {@self compassion ?compassion}

    (bind ?intellect-deviation (trait-deviation ?intellect))
    (bind ?openness-deviation (trait-deviation ?openness))
    (bind ?orderliness-deviation (trait-deviation ?orderliness))
    (bind ?enthusiasm-deviation (trait-deviation ?enthusiasm))
    (bind ?volatility-deviation (trait-deviation ?volatility))

    (effects
      (mint-argmax {@self cognitive-style} k-voice-argmax-floor abstract-cognition
        abstract-cognition
          (- (* 2.0 ?intellect-deviation) ?volatility-deviation)
        logical-cognition
          (- (+ (* 2.0 ?intellect-deviation) ?orderliness-deviation) ?enthusiasm-deviation)
        sensory-cognition
          (+ (* 2.0 ?openness-deviation) ?volatility-deviation)
        affective-cognition
          (- (+ (* 2.0 ?volatility-deviation) (trait-deviation ?compassion)) ?intellect-deviation)
        narrative-cognition
          (+ (* 2.0 ?enthusiasm-deviation) (trait-deviation ?assertiveness))
        associative-cognition
          (- (+ ?openness-deviation ?enthusiasm-deviation) ?orderliness-deviation)))))
