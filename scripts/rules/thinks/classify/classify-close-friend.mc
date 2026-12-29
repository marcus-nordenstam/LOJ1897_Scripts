; ----------------------------------------------------------------------------
; close-friend (classifier) - the close friend: a friend @self adores, cares for (cherish or love) and
; trusts (trust or rely). It forms when all four hold, and goes when any of them is lost.
; ----------------------------------------------------------------------------

(think classify-close-friend
  (answer half-hourly)
  (and
    (try
      (role ?other {@self friend ?other} {@self adore ?other} {@self care-feeling ?other}
                   {@self trust-feeling ?other} -{@self close-friend ?other}
        (effects (begin-belief {@self close-friend ?other}))))
    (try
      (role ?other {@self close-friend ?other}
                   (or -{@self friend ?other} (none {@self adore ?other}) (none {@self care-feeling ?other})
                       (none {@self trust-feeling ?other}))
        (effects (end-belief {@self close-friend ?other}))))))
