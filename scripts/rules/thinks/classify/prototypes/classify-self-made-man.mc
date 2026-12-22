; self-made-man: rising trajectory + arrived class + low breeding + reputable.
(think classify-self-made-man
  ; Toggle over the situation bands + repute (a Tier-2 sibling this reads);
  ; breeding is birth-seeded (inert). It drops when any input band toggles off.
  (rng-stream behaviour)
  (belief {@self class-situation ?, breeding ?breeding}
    (effects
      (mint-band {@self prototype}
        (* (prob <rising @self>)
           (clamp (+ (prob <middle-class @self>)
                     (prob <upper-class @self>)) 0.0 1.0)
           (<= ?breeding 0.40)
           (clamp (+ (prob <exemplary @self>)
                     (prob <respectable @self>)) 0.0 1.0))
        self-made-man 0.5))))
