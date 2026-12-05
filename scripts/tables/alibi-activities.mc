; ----------------------------------------------------------------------------
; alibi_activities - what a man may say he was doing instead of what he did (Merlin
; docs/plans/deception_plan.md, "The alibi, the bluff, the correction"): each an act the town already
; does, read by activity-lies (funcs/lies.mc), which captures who is said to do it, where and when; the
; vet weighs each by who could contradict it.
;
;   activity - the alibi.
;   act      - the act said: ?subject the man, ?place where (a place of its venue's kind he knows),
;              ?when its time.
;   venue    - the kind of place it is done at, @nothing for none.
; ----------------------------------------------------------------------------

(define-table alibi_activities
  (capture ?subject ?place ?when)
  (fields activity act venue)
  (record walk {?subject wander /during ?when} @nothing)
  (record drink {?subject go-drink /at ?place /during ?when} [k pub-building]))
