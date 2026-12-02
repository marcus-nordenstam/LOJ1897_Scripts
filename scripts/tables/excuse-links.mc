; ----------------------------------------------------------------------------
; excuse_links - the ways a man explains away a link between him and a thing of his found where it
; should not be (Merlin docs/plans/deception_plan.md, "The answer": excuse-lie), each an act the town
; already does, ended before the crime: it was stolen from him, he gave it away, he left it somewhere.
; Read by excuse-lies (funcs/lies.mc), which captures the thing, its kind and the instant the act ended before;
; the vet weighs each by what it asserts.
;
;   excuse - the way it explains the link.
;   act    - the act said: ?thing the thing, ?kind its kind (what is said stolen: a knife, not that
;            knife), ?before the instant it ended before.
; ----------------------------------------------------------------------------

(define-table excuse_links
  (capture ?thing ?kind ?before)
  (fields excuse act)
  (record stolen {@unknown steal @self ?kind /i ? ?before})
  (record gave {@self give ?thing @unknown /i ? ?before})
  (record left {@self put ?thing @unknown /i ? ?before}))
