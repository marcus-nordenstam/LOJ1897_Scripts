; ----------------------------------------------------------------------------
; meals.mc - a home's meals as its members reckon them: each an occasion held at the home on a
; weekly interval (tables/household-meals.mc), due from its lead before it starts until its tail
; after it ends, its table kept until it ends.
; ----------------------------------------------------------------------------

; (meal-lead ?meal) - the hours before ?meal, an occasion or a kind of meal, starts a member makes
; for home to be at it.
(define-func meal-lead (?meal)
  (bind 0 ?ml-lead)
  (for-each-row household_meals [/meal ?ml-kind] [/lead ?ml-each]
    (if (is-a ?meal ?ml-kind)
        (then (bind ?ml-each ?ml-lead) (break))))
  ?ml-lead)

; (meal-tail ?meal) - the hours after ?meal ends a member come late may still eat it.
(define-func meal-tail (?meal)
  (bind 0 ?mt-tail)
  (for-each-row household_meals [/meal ?mt-kind] [/tail ?mt-each]
    (if (is-a ?meal ?mt-kind)
        (then (bind ?mt-each ?mt-tail) (break))))
  ?mt-tail)

; (meal-tabled ?meal) - the household keeps its table over ?meal.
(define-func meal-tabled (?meal)
  (bind @false ?mtb-tabled)
  (for-each-row household_meals [/meal ?mtb-kind] [/table ?mtb-each]
    (if (is-a ?meal ?mtb-kind)
        (then (bind ?mtb-each ?mtb-tabled) (break))))
  ?mtb-tabled)

; (meal-due ?meal ?held-on) - ?meal, held on ?held-on, is to be eaten now.
(define-func meal-due (?meal ?held-on)
  (due ?held-on (meal-lead ?meal) (meal-tail ?meal)))

; (table-due ?meal ?held-on) - the household keeps its table over ?meal, held on ?held-on, now.
(define-func table-due (?meal ?held-on)
  (and (due ?held-on (meal-lead ?meal) 0) (meal-tabled ?meal)))

; (table-rise-hour ?home) - the hour the table @self keeps at ?home rises: the hour after the
; last minute of the meal it is kept over now.
(define-func table-rise-hour (?home)
  (bind @nothing ?tr-rise)
  (for-each ?tr-venue (every {[k meal] venue ?home})
    (bind ?tr-venue.subject ?tr-meal)
    (for-each ?tr-held (every {?tr-meal held-on ?})
      (if (table-due ?tr-meal ?tr-held.target)
          (then (bind (+ (hour (next-end ?tr-held.target (time seconds))) 1) ?tr-rise)))))
  ?tr-rise)

; (meal-known ?meal ?home) - @self holds when ?meal, a kind of meal, is held at ?home.
(define-func meal-known (?meal ?home)
  (bind (o /known ?meal {@o venue ?home}) ?mk-meal)
  (and (substantial ?mk-meal) (substantial (any <when ?mk-meal>))))

; (meal-hours ?meal) - the hours a household's cook sets ?meal, a kind of meal, on.
(define-func meal-hours (?meal)
  (bind @nothing ?mh-hours)
  (for-each-row household_meals [/meal ?mh-kind] [/held-on ?mh-each]
    (if (= ?meal ?mh-kind)
        (then (bind ?mh-each ?mh-hours) (break))))
  ?mh-hours)
