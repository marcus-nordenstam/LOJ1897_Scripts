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

    (bind ?intellect-deviation (trait-deviation ?intellect))
    (bind ?assertiveness-deviation (trait-deviation ?assertiveness))
    (bind ?compassion-deviation (trait-deviation ?compassion))
    (bind ?politeness-deviation (trait-deviation ?politeness))

    (effects
      (mint-argmax {@self talk-role} k-voice-argmax-floor explainer-role
        explainer-role
          (* 2.0 ?intellect-deviation)
        storyteller-role
          (+ (* 2.0 (trait-deviation ?enthusiasm)) ?assertiveness-deviation)
        harmonizer-role
          (+ (* 2.0 ?compassion-deviation) ?politeness-deviation)
        challenger-role
          (- (- ?intellect-deviation (* 2.0 ?compassion-deviation)) ?politeness-deviation)
        authority-role
          (+ (* 2.0 (trait-deviation ?narcissism)) ?assertiveness-deviation)))))
