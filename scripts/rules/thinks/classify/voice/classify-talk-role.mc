; ----------------------------------------------------------------------------
; talk-role (classifier). The stance a man takes in talk: the strongest of five composites of his
; traits' deviations from the mean (mint-argmax), each weighted as written here. His traits never
; change, so it fires once.
; ----------------------------------------------------------------------------

(think classify-talk-role
  (belief {@self intellect ?intellect}
          {@self enthusiasm ?enthusiasm}
          {@self assertiveness ?assertiveness}
          {@self compassion ?compassion}
          {@self politeness ?politeness}
          {@self narcissism ?narcissism}

    (bind (trait-deviation ?intellect) ?intellect-deviation)
    (bind (trait-deviation ?assertiveness) ?assertiveness-deviation)
    (bind (trait-deviation ?compassion) ?compassion-deviation)
    (bind (trait-deviation ?politeness) ?politeness-deviation)

    (effects
      (mint-argmax {@self talk-role} k-voice-argmax-floor [k explainer-role]
        [k explainer-role]
          (* 2.0 ?intellect-deviation)
        [k storyteller-role]
          (+ (* 2.0 (trait-deviation ?enthusiasm)) ?assertiveness-deviation)
        [k harmonizer-role]
          (+ (* 2.0 ?compassion-deviation) ?politeness-deviation)
        [k challenger-role]
          (- (- ?intellect-deviation (* 2.0 ?compassion-deviation)) ?politeness-deviation)
        [k authority-role]
          (+ (* 2.0 (trait-deviation ?narcissism)) ?assertiveness-deviation)))))
