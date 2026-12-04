; ----------------------------------------------------------------------------
; table-meals.mc - SITTING AT A TABLE AND EATING IS A MEAL. Men eating together at one table - a
; household at its kitchen's, guests at a wedding's, diners in a pub's bar-room - take part in one meal,
; an occasion of its kind (concepts.mon) each holds his own copy of. A household's meal is held at its
; home's table on hours its members know (funcs/meals.mc); any other is known by its kind, its table and
; the day, as the men eating at it know it (thinks/table-meal-think.mc): the table is the room he eats
; in. A man takes part in a meal by eating at it (dines-at), so whom he sees eating there takes part in
; it too. Eating is the meal's own act (tasks/eat-task.mc); a talk two eaters have at it is started
; within it.
; ----------------------------------------------------------------------------

; (meal-at ?meal ?place) - the meal of the kind ?meal @self eats at ?place, as he knows it: the one held
; there on hours he knows (his household's), else the one held today at the table he eats at there
; (table-meal-at); @nothing.
(define-func meal-at (?meal ?place)
  (bind (o /known <occasion-at ?meal ?place>) ?ma-held)
  (flip (substantial ?ma-held) ?ma-held (table-meal-at ?meal ?place)))

; (table-meal-at ?meal ?place) - the meal of the kind ?meal held now, today, at a table of ?place - a
; room of it - as @self knows it; @nothing.
(define-func table-meal-at (?meal ?place)
  (bind @nothing ?tma-meal)
  (for-each ?tma-each (every <occasion-at ?meal ?>)
    (bind (any {?tma-each held-on ?}) ?tma-on)
    (if (and (is-belief ?tma-on) (is-table-meal ?tma-each) (within-place (occasion-place-of ?tma-each) ?place)
             (due ?tma-on.target 0 0))
        (then (bind ?tma-each ?tma-meal) (break))))
  ?tma-meal)

; (is-table-meal ?activity) - ?activity is a meal held at a table, a room, not at a home on its
; household's hours.
(define-func is-table-meal (?activity)
  (bind (any {?activity venue ?}) ?itm-held)
  (and (is-belief ?itm-held) (is-a ?activity [k meal]) (is-a ?itm-held.target [k room])))

; (dines-at ?other ?meal) - ?other eats at the table of ?meal, as @self sees him: in its room, eating.
(define-func dines-at (?other ?meal)
  (and (at-occasion-place ?other (occasion-place-of ?meal))
       (substantial (any {?other EAT ? ?}))))

; (meal-day) - the day a meal at a table is held on: today, its whole length. Its kind says which meal
; of the day it is.
(define-func meal-day ()
  (occasion-held-on (time date) 0 k-meal-day-hours))

(define-const k-meal-day-hours 24)
