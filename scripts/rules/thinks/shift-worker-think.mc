; ----------------------------------------------------------------------------
; shift-worker (think) - @self holds the WORKER's role in a shift while his job's working hours there
; are on, or about to be (on-shift, funcs/shifts.mc): the shift of his job's org at its workplace in
; those hours, one for every man who works them (concepts.mon), held on the workplace's premises.
; What the role offers is the shift's (tables/activity-roles.mc, funcs/activities.mc).
; ----------------------------------------------------------------------------

(think shift-worker
  (role ?job {@self job ?job}
    (role ?org {?job org ?org}
      (role ?wp {?org workplace ?wp}
        (when (latch-eval (current-shift ?job): ?hours)
              (poll (on-shift ?hours)))
        (effects
          (o [k shift] {@o org ?org} {@o held-on ?hours}): ?shift
          (take-role ?shift [k worker])
          (bind (place-holding ?wp) ?premises)
          (if (and (substantial ?premises) (unsubstantial (any {?shift premises ?})))
              (then (begin-belief {?shift premises ?premises}))))
        (cease (leave-role (tolerate (o /known [k shift] {@o org ?org} {@o held-on ?hours})) [k worker]))))))
