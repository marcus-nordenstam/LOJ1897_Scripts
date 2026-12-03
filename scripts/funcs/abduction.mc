; ----------------------------------------------------------------------------
; impression-evidenced (define-func /abduce) - what a gate's read of the actor's <trait> evidences
; to one who sees him do the act: [<impression kind> <weight>] from the impressions table, or @fail
; for a trait that evidences nothing. The engine asks it once per trait as it builds its abduction
; index, and mints the state declared (flags abduced) at that weight.
; ----------------------------------------------------------------------------
(define-func /abduce impression-evidenced (?trait)
  (flip (table-match impressions trait ?trait kind ?kind weight ?weight) [?kind ?weight] @fail))
