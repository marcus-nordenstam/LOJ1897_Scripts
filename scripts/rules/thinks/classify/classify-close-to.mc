; ----------------------------------------------------------------------------
; close-to (classifier) - the close friend tie: a friend @self has come to adore, or to rely on.
; It forms when the friendship and either feeling hold, and it goes when neither feeling is
; left or the friendship ends. The tie is what makes a friend close (concepts.mon close-ties).
; ----------------------------------------------------------------------------

(think classify-close-to
  (and
    (try
      (role ?other {@self friend ?other} {@self adore|rely ?other} -{@self close-to ?other}
        (effects (begin-belief {@self close-to ?other}))))
    (try
      (role ?other {@self close-to ?other}
                   (or -{@self friend ?other} (none {@self adore|rely ?other}))
        (effects (end-belief {@self close-to ?other}))))))
