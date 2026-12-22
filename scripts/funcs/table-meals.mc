; ----------------------------------------------------------------------------
; table-meals.mc - SITTING AT A TABLE AND EATING IS A MEAL. Men eating together at one table - a
; household at its kitchen's, guests at a wedding's, diners in a pub's bar-room - take part in one meal,
; an occasion of its kind (concepts.mon) each holds his own copy of. A household's meal is held at its
; home's table on hours its members know (funcs/meals.mc); any other is known by its kind, its table and
; the day, as the men eating at it know it (make-meal): its venue is the table he eats
; at, the one nearest him in the room, or the room itself where it holds none (table-at). A man takes
; part in a meal by eating at it (dines-at), so whom he sees eating there takes part in it too. Eating
; is the meal's own act (tasks/eat-task.mc); the meal allows talk among its eaters (its (.allows ..),
; ontology/concepts.mon), and a talk two eaters have at it is started within it.
; ----------------------------------------------------------------------------

; (make-meal ?eat ?within) - the meal @self's running eat ?eat is the own act of, which its driver named
; none for: the one held at ?eat's place on hours he knows (his household's), else, from his first bite
; (EAT), the meal of its kind held today at the table he eats at (table-at) - he makes it, or holds his
; own copy of the one the others eating there hold, the same meal by its kind, its table and its day.
; It is started within ?within, the activity his eating was a part of before it stood - the wedding he
; attends in that house, the shift held in that building - recorded once, as he first holds it.
; @nothing before his first bite there.
(define-func make-meal (?eat ?within)
  (bind (o /known <occasion-at ?eat.target ?eat.auxiliary>) ?mm-meal)
  (if (and (unsubstantial ?mm-meal) (substantial (any {@self EAT ? ? /ever /(caused-by ?eat)})))
      (then
        (bind (table-at @self) ?mm-table)
        (o <occasion-at ?eat.target ?mm-table> {@o held-on (meal-day)}): ?mm-made
        (if (and (is-object ?within) (unsubstantial (any {?mm-made occasion ?})))
            (then (begin-belief {?mm-made occasion ?within})))
        (bind ?mm-made ?mm-meal)))
  ?mm-meal)

; (meal-at ?meal ?place) - the meal of the kind ?meal @self eats at ?place, as he knows it: the one held
; there on hours he knows (his household's), else the one held today at the table he eats at there
; (table-meal-at); @nothing.
(define-func meal-at (?meal ?place)
  (bind (o /known <occasion-at ?meal ?place>) ?ma-held)
  (flip (substantial ?ma-held) ?ma-held (table-meal-at ?meal ?place)))

; (table-meal-at ?meal ?place) - the meal of the kind ?meal held now, today, at a table of ?place - a
; table in it, or a room of it - as @self knows it; @nothing.
(define-func table-meal-at (?meal ?place)
  (bind @nothing ?tma-meal)
  (for-each ?tma-each (every <occasion-at ?meal ?>)
    (bind (any /most-substantial {?tma-each held-on ?}) ?tma-on)
    (if (and (is-belief ?tma-on) (is-table-meal ?tma-each) (within-place (occasion-place-of ?tma-each) ?place)
             (due ?tma-on.target 0 0))
        (then (bind ?tma-each ?tma-meal) (break))))
  ?tma-meal)

; (is-table-meal ?activity) - ?activity is a meal held at a table, or a room, not at a home on its
; household's hours.
(define-func is-table-meal (?activity)
  (bind (venue-of ?activity) ?itm-held)
  (and (is-a ?activity meal) (is-object ?itm-held)
       (or (is-a ?itm-held table) (is-a ?itm-held room))))

; (dines-at ?other ?meal) - ?other takes part in ?meal at its table, as @self sees him: at it
; (table-at), eating or lingering after his last bite (thinks/linger-think.mc) - @self himself while
; his meal is under way, between bites too, or while he lingers at it as its diner.
(define-func dines-at (?other ?meal)
  (and (eq (table-at ?other) (venue-of ?meal))
       (or (substantial (any {?other EAT ? ?}))
           (lingers-after-bite ?other)
           (and (eq ?other @self)
                (or (substantial (any {@self eat ? ?})) (substantial (any {@self take-part ?meal ?})))))))

; (lingers-after-bite ?other) - ?other's last bite, as @self saw it, ended no longer ago than a diner
; lingers at the table.
(define-func lingers-after-bite (?other)
  (bind (any /most-substantial <last-ate ?other ? ?>:@o) ?lab-bite)
  (and (is-belief ?lab-bite) (< (time seconds) (+ (end-time ?lab-bite) (seconds k-linger-minutes min)))))

; (table-at ?who) - the table ?who eats at, as @self knows where he is: the table nearest him in his
; room, else the room itself; @nothing.
(define-func table-at (?who)
  (bind (tolerate (spatial ?who space)) ?ta-room)
  (bind ?ta-room ?ta-table)
  (bind -1.0 ?ta-nearest)
  (if (substantial ?ta-room)
      (then
        (for-each ?ta-each (tolerate (spatial ?ta-room contents table))
          (bind (distance ?who ?ta-each) ?ta-distance)
          (if (and (not (unknown ?ta-distance)) (or (< ?ta-nearest 0.0) (< ?ta-distance ?ta-nearest)))
              (then (bind ?ta-each ?ta-table) (bind ?ta-distance ?ta-nearest))))))
  ?ta-table)

; (meal-day) - the day a meal at a table is held on: today, its whole length. Its kind says which meal
; of the day it is.
(define-func meal-day ()
  (occasion-held-on (time date) 0 k-meal-day-hours))

(define-const k-meal-day-hours 24)
