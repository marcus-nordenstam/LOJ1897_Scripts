; ----------------------------------------------------------------------------
; classify-unease - a man talking with someone he is not close to - no friend, partner, kin or
; family of his - is ill at ease in that talk: it forms when he takes part in it with such a one, and it goes when he no longer
; takes part. The motive of smalltalk (drivers/smalltalk-driver.mc).
; ----------------------------------------------------------------------------

(think classify-unease
  (lod presented)
  (and
    (try
      (role ?talk {?talk participant @self} -{@self unease ?talk}
        (role ?other (bb-public-members ?talk bbk-roster)
                     (in-talk ?other ?talk)
                     -{@self (labels-named-under [k friend-ties]) ?other}
                     -{@self (labels-named-under [k intimate-ties]) ?other}
                     -{@self (labels-under [k kin-group] [k immediate-family-group]) ?other}
                     (neq ?other @self)
          (effects (begin-belief {@self unease ?talk})))))
    (try
      (role ?talk {@self unease ?talk} -{?talk participant @self}
        (effects (end-belief {@self unease ?talk}))))))
