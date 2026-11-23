; ----------------------------------------------------------------------------
; aka-refuted - the belief that two objects are one man ends once @self holds what excludes it
; (identity plan R15, R21, R27): a value both are held to have refutes it; @self sees both at once; or
; one is held dead and @self sees the other alive. Any other alibi is reasoning of its own.
; ----------------------------------------------------------------------------

(think aka-refuted
  (role ?object {?object aka ? /maybe}
    (role ?man {?object aka ?man /maybe}:?aka
      (when (poll (or (identity-refuted ?object ?man)
                      (and (in-sight ?object) (in-sight ?man))
                      (and (substantial (any {?object condition [k dead]})) (in-sight ?man))
                      (and (substantial (any {?man condition [k dead]})) (in-sight ?object)))))
      (effects (end-belief ?aka)))))
