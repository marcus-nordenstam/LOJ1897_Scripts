; ----------------------------------------------------------------------------
; classify-secret-crime - FEAR OF EXPOSURE (Merlin docs/plans/deception_plan.md, "Where a secret
; comes from"): a crime @self remembers doing makes a SET of secrets with the crime their one root -
; the act, the acts of his it was done for, his whereabouts across it, what he holds of its victim
; and what he meant toward him (what-exposes, funcs/secrets.mc). Of the acts of one task the most
; precise is the crime (lowest-crime): the strangling, not the kill it was the means of.
; ----------------------------------------------------------------------------

(think classify-secret-crime
  (role ?victim {@self (facet-labels reportable_crime) ?victim /past}:?crime
    (when (and (lowest-crime ?crime) (unsubstantial (secret ?crime))))
    (effects
      (for-each ?member (what-exposes ?crime)
        (set-secret ?member ?crime)))))
