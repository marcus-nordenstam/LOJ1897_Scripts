; ----------------------------------------------------------------------------
; table-meal (think) - @self, eating (EAT) at his meal (eat), from its first bite, at a place where no
; meal of his household is held, takes part in the meal of its kind held today at the table he eats at,
; the one nearest him in his room, else the room (table-at, funcs/table-meals.mc): he makes it, or holds
; his own copy of the one the others
; eating there hold, the same meal by its kind, its table and its day. It is started within the
; activity he takes part in that the table is held in - the wedding he attends in that house, the shift
; held on those premises (activity-holding) - recorded once, as he first holds it.
; ----------------------------------------------------------------------------

(think table-meal
  (belief ?eat {@self eat ? ?}:?eat {@self EAT ? ? /ever /caused_by ?eat}
    (when (none <occasion-at ?eat.target ?eat.auxiliary>))
    (effects
      (bind (table-at @self) ?table)
      (o <occasion-at ?eat.target ?table> {@o held-on (meal-day)}): ?table-meal
      (if (unsubstantial (any {?table-meal occasion ?}))
          (then
            (bind (activity-holding ?table) ?within)
            (if (substantial ?within)
                (then (begin-belief {?table-meal occasion ?within}))))))))
