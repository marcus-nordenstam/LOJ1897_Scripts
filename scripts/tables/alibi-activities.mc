; ----------------------------------------------------------------------------
; alibi_activities - what a man may say he was doing instead of what he did (Merlin
; docs/plans/deception_plan.md, "The alibi, the bluff, the correction"): each an act the town already
; does, read by activity-lies (funcs/lies.mc), which captures who is said to do it, where and when; the
; vet weighs each by who could contradict it.
;
;   activity - the alibi.
;   act      - the act said: ?subject the man, ?place where (a place of its venue's kind he knows),
;              ?start and ?end its time.
;   venue    - the kind of place it is done at, @nothing for none.
; ----------------------------------------------------------------------------

(define-table alibi_activities
  (capture ?subject ?place ?start ?end)
  (fields activity act venue)
  (record walk {?subject wander /i ?start ?end} @nothing)
  (record drink {?subject go-drink /at ?place /i ?start ?end} [k pub-building]))
