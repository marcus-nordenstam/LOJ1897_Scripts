; ----------------------------------------------------------------------------
; meals.mc - a home's meals as its members reckon them: each an occasion held at the home on a
; weekly interval (tables/household-meals.mc), due from its lead before it starts until its tail
; after it ends, its table kept until it ends.
; ----------------------------------------------------------------------------

; (meal-lead ?meal) - the hours before ?meal, an occasion or a kind of meal, starts a member makes
; for home to be at it.
(define-func meal-lead (?meal)
  (bind ?ml-lead 0)
  (for-each-row household-meals /(meal ?ml-kind) /(lead ?ml-each)
    (if (is-a ?meal ?ml-kind)
        (then (bind ?ml-lead ?ml-each) (break))))
  ?ml-lead)

; (meal-known ?meal ?home) - @self holds when ?meal, a kind of meal, is held at ?home.
(define-func meal-known (?meal ?home)
  (bind ?mk-meal (o /known <occasion-at ?meal ?home>))
  (and (substantial ?mk-meal) (substantial (any <when ?mk-meal>))))

; (meal-hours ?meal) - the hours a household's cook sets ?meal, a kind of meal, on.
(define-func meal-hours (?meal)
  (bind ?mh-hours @nothing)
  (for-each-row household-meals /(meal ?mh-kind) /(held-on ?mh-each)
    (if (= ?meal ?mh-kind)
        (then (bind ?mh-hours ?mh-each) (break))))
  ?mh-hours)

; (meal-utility-band) - a hungry man wants his meal as a need, a famished one as a crisis.
(define-func /inline meal-utility-band ()
  (flip (any {@self satiety famished}) crisis need))

(define-func eat-dining-out (?place)
  (tolerate (or (is-a ?place pub-building) (is-a ?place restaurant-building))): ?dining-out
  ?dining-out)

(define-func eat-affordable (?meal ?place)
  (any /most-substantial {@self carrying-cash-pile.count ?coins=0})
  (or (not (eat-dining-out ?place)) (>= ?coins (price ?meal ?place))): ?affordable
  ?affordable)

; A food item @self carries stowed about him - his lunch - or @nothing.
(define-func stowed-portion ()
  (bind ?portion @nothing)
  (for-each ?held (tolerate (spatial @self grip))
    (if (and (is-a ?held food) (not (is-a ?held pile)))
        (then (bind ?portion ?held) (break))))
  ?portion)
