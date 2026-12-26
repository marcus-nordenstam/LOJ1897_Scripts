; ----------------------------------------------------------------------------
; family-by-marriage-ended (reflex) - a marriage that ends while both live - she was put away, or
; divorced - leaves the wife a spouse in her husband's family no more, and a member of it only while a
; child of hers was born into it; a marriage ended by a death changes no family.
; ----------------------------------------------------------------------------

(reflex {?partner spouse ?other /ever}:?spouse
  (on ended)
  (belief (unsubstantial (any <dead ?partner>))
          (unsubstantial (any <dead ?other>)))
  (effects (leave-family (wife-in ?spouse) (husband-in ?spouse))))

; (leave-family ?wife ?husband) - ?wife is a spouse in her family with ?husband no more, and a
; member of it only while a child of hers was born into it.
(define-func leave-family (?wife ?husband)
  (bind (family-of ?wife) ?left)
  (if (and (substantial ?left) (eq ?left (family-of ?husband)))
      (then
        (end-belief {?wife family ?left})
        (if (not (parent-in ?left ?wife))
            (then (end-belief {?left member ?wife}))))))
