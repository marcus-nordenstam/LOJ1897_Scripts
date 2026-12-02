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

; (meal-known ?meal ?home) - @self holds when ?meal, a kind of meal, is held at ?home.
(define-func meal-known (?meal ?home)
  (bind (o /known <occasion-at ?meal ?home>) ?mk-meal)
  (and (substantial ?mk-meal) (substantial (any <when ?mk-meal>))))

; (meal-hours ?meal) - the hours a household's cook sets ?meal, a kind of meal, on.
(define-func meal-hours (?meal)
  (bind @nothing ?mh-hours)
  (for-each-row household_meals [/meal ?mh-kind] [/held-on ?mh-each]
    (if (= ?meal ?mh-kind)
        (then (bind ?mh-each ?mh-hours) (break))))
  ?mh-hours)

; (meal-utility-band) - a hungry man wants his meal as a need, a famished one as a crisis.
(define-func /inline meal-utility-band ()
  (flip (any {@self satiety [k famished]}) crisis need))

(define-func eat-dining-out (?place)
  (tolerate (or (is-a ?place [k pub-building]) (is-a ?place [k restaurant-building]))): ?dining-out
  ?dining-out)

(define-func eat-affordable (?meal ?place)
  (any {@self carrying-cash-pile.count ?coins=0})
  (or (not (eat-dining-out ?place)) (>= ?coins (price ?meal ?place))): ?affordable
  ?affordable)

; A food item @self carries stowed about him - his lunch - or @nothing.
(define-func stowed-portion ()
  (bind @nothing ?portion)
  (for-each ?held (tolerate (spatial @self grip))
    (if (and (is-a ?held [k food]) (not (is-a ?held [k pile])))
        (then (bind ?held ?portion) (break))))
  ?portion)
