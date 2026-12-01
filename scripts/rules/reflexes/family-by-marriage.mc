; ----------------------------------------------------------------------------
; family-by-marriage (reflex) - a couple @self holds married are spouses in one family: the
; husband's, the wife's merged into it (funcs/family.mc). A marriage that ends while both live - she
; was put away, or divorced - leaves the wife a spouse in it no more, and a member of it only while a
; child of hers was born into it; a marriage ended by a death changes no family.
; ----------------------------------------------------------------------------

(reflex {?partner spouse|husband|wife ?other /ever}:?spouse
  (when (or (dirty-born) (dirty-ended)))
  (effects
    (cond (case (not (dirty-ended)) (wed-families (husband-in ?spouse) (wife-in ?spouse)))
          (case (and (unsubstantial (any {?partner condition [k dead]}))
                     (unsubstantial (any {?other condition [k dead]})))
                (leave-family (wife-in ?spouse) (husband-in ?spouse)))
          (else @nothing))))

; (leave-family ?wife ?husband) - ?wife is a spouse in her family with ?husband no more, and a
; member of it only while a child of hers was born into it.
(define-func leave-family (?wife ?husband)
  (bind (family-of ?wife) ?left)
  (if (and (substantial ?left) (eq ?left (family-of ?husband)))
      (then
        (end-belief {?wife family ?left})
        (if (not (parent-in ?left ?wife))
            (then (end-belief {?left member ?wife}))))))

; (parent-in ?family ?person) - @self holds ?person the parent of a child born into ?family.
(define-func parent-in (?family ?person)
  (bind @false ?parent)
  (for-each ?born-in (every {? birth-family ?family})
    (if (or (substantial (any {?born-in.subject parent|mother|father ?person}))
            (substantial (any {?person child|son|daughter ?born-in.subject})))
        (then (bind @true ?parent) (break))))
  ?parent)
