; ----------------------------------------------------------------------------
; vow-realized reconciles the betrothal with the marriage the exchanged vows make (wed,
; tasks/wed-task.mc) - it gates on fiancee / spouse, not on any attend token, so it stays here.
; ----------------------------------------------------------------------------

; An occasion's day gone by unattended: the obligation lapses and strains @self over the missed
; occasion, the strain caused by its date, which he still remembers.
(think attendance-lapsed
  (role ?occ {?occ held-on ?held-on}:?date
             {@self obligation {@self attend ?occ} ?}
    (when (held-before-today ?held-on))
    (effects
      (any {@self obligation {@self attend ?occ} ?}): ?obligation
      (mint-pressure-caused [k obligation-strain] ?occ 336.0 ?date)
      (end-belief ?obligation))))

(think vow-realized
  (role ?betrothed {@self fiancee ?betrothed}
                   {@self spouse ?betrothed}
    (effects
      (end-belief {@self fiancee ?betrothed}))))

; Married to ?p, @self no longer holds ?p betrothed to @self: a betrothal still held of ?p would
; remarry the two the moment the marriage ended (fiancee-reciprocate).
(think betrothal-realized
  (role ?p {?p fiancee @self}
           {@self spouse ?p}
    (effects (end-belief {?p fiancee @self}))))

(define-func held-before-today (?held-on)
  (date-before-today (date (held-on-start ?held-on))))
