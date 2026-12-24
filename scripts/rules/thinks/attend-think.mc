; ----------------------------------------------------------------------------
; vow-realized reconciles the betrothal with the marriage the exchanged vows make (wed,
; tasks/wed-task.mc) - it gates on fiancee / spouse, not on any attend token, so it stays here.
; ----------------------------------------------------------------------------

; An occasion's day gone by unattended: the obligation lapses, and @self feels a light guilt over the
; occasion he missed, caused by its date, which he still remembers.
(think attendance-lapsed
  (role ?occ {?occ held-on ?held-on}:?date
             <obliged-to-attend @self ?occ ?>
    (when (held-before-today ?held-on))
    (effects
      (any /most-substantial <obliged-to-attend @self ?occ ?>:@o): ?obligation
      (feel guilt ?occ k-lapsed-duty-weight @false k-lapsed-duty-hours @nothing ?date @nothing)
      (end-belief ?obligation))))

(think vow-realized
  (role ?betrothed {@self fiancee ?betrothed}
                   {@self spouse ?betrothed}
    (effects
      (end-belief {@self fiancee ?betrothed}))))

(define-func held-before-today (?held-on)
  (date-before-today (date (held-on-start ?held-on))))
