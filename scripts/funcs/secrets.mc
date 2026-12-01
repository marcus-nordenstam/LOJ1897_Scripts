; ----------------------------------------------------------------------------
; secrets.mc - what a man keeps secret (Merlin docs/plans/deception_plan.md, "The secret", "Where a
; secret comes from"). A secret is a belief kept for a ROOT, the belief its motive stands on
; (set-secret / secret).
; ----------------------------------------------------------------------------

; (crime-act ?act) - ?act, a belief, is an act the law punishes.
(define-func crime-act (?act)
  (and (is-belief ?act) (has-facet ?act.label reportable_crime)))

; (crime-root ?secret) - the crime ?secret, a belief @self keeps secret, is kept for; @nothing when it
; is kept for no crime.
(define-func crime-root (?secret)
  (bind @nothing ?cr-root)
  (for-each ?cr-each (secret ?secret)
    (if (crime-act ?cr-each)
        (then (bind ?cr-each ?cr-root) (break))))
  ?cr-root)
