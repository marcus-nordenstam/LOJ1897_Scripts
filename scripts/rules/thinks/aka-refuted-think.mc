; ----------------------------------------------------------------------------
; aka-refuted - the belief that two objects are one man ends once @self holds what excludes it
; (identity plan R15, R21, R27): a value both are held to have refutes it; @self sees both at once; or
; one is held dead and @self sees the other alive. Any other alibi is reasoning of its own.
; One activation per man @self holds such beliefs about, however many men he may be.
; ----------------------------------------------------------------------------

(think aka-refuted
  (role ?object {?object aka ? /maybe}
    (when (poll (holds-excluded-aka ?object)))
    (effects
      (for-each ?aka (every {?object aka ? /maybe})
        (if (aka-excluded ?object ?aka.target)
            (then (end-belief ?aka)))))))
