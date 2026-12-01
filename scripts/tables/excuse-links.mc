; ----------------------------------------------------------------------------
; excuse_links - the ways a man explains away a link between him and a thing of his found where it
; should not be (Merlin docs/plans/deception_plan.md, "The answer": excuse-lie), each an act the town
; already does: it was stolen from him (steal), he gave it away (give), he left it somewhere (put).
; Read by excuse-lies (funcs/lies.mc); the vet weighs each by what it asserts.
;
;   excuse - the act that explains the link: stolen, gave or left.
; ----------------------------------------------------------------------------

(define-table excuse_links
  (fields excuse)
  (record stolen)
  (record gave)
  (record left))
