; ----------------------------------------------------------------------------
; found-out - the unease that a liaison will come out is over once the one deceived knows of it.
; ----------------------------------------------------------------------------

(think found-out
  (role ?deceived {@self (faithful-tie-labels) ?deceived}
    (belief {@self emotion anxiety {@self lover|HAVE-SEX-WITH ? /ever}}:?anxiety
            (told-already ?anxiety.auxiliary ?deceived))
    (effects (end-belief ?anxiety))))
