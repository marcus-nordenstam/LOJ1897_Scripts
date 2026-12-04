; ----------------------------------------------------------------------------
; close-to (classifier) - the close friend: a friend @self adores, cares for (cherish or love) and
; trusts (trust or rely). It forms when all four hold, and goes when any of them is lost.
; ----------------------------------------------------------------------------

(think classify-close-to
  (and
    (try
      (role ?other {@self friend ?other} {@self adore ?other} {@self cherish|love ?other}
                   {@self trust|rely ?other} -{@self close-to ?other}
        (effects (begin-belief {@self close-to ?other}))))
    (try
      (role ?other {@self close-to ?other}
                   (or -{@self friend ?other} (none {@self adore ?other}) (none {@self cherish|love ?other})
                       (none {@self trust|rely ?other}))
        (effects (end-belief {@self close-to ?other}))))))
