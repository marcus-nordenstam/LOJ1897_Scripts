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

    (bind (trait-deviation ?intellect) ?intellect-deviation)
    (bind (trait-deviation ?openness) ?openness-deviation)
    (bind (trait-deviation ?orderliness) ?orderliness-deviation)
    (bind (trait-deviation ?enthusiasm) ?enthusiasm-deviation)
    (bind (trait-deviation ?volatility) ?volatility-deviation)

    (effects
      (mint-argmax {@self cognitive-style} k-voice-argmax-floor [k abstract-cognition]
        [k abstract-cognition]
          (- (* 2.0 ?intellect-deviation) ?volatility-deviation)
        [k logical-cognition]
          (- (+ (* 2.0 ?intellect-deviation) ?orderliness-deviation) ?enthusiasm-deviation)
        [k sensory-cognition]
          (+ (* 2.0 ?openness-deviation) ?volatility-deviation)
        [k affective-cognition]
          (- (+ (* 2.0 ?volatility-deviation) (trait-deviation ?compassion)) ?intellect-deviation)
        [k narrative-cognition]
          (+ (* 2.0 ?enthusiasm-deviation) (trait-deviation ?assertiveness))
        [k associative-cognition]
          (- (+ ?openness-deviation ?enthusiasm-deviation) ?orderliness-deviation)))))
