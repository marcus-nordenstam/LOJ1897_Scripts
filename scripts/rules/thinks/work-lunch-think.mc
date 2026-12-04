; ----------------------------------------------------------------------------
; work-lunch (think) - LUNCH AT WORK is a meal of its own, spawned by the shift at lunchtime: @self,
; holding the worker's role in a shift and standing within its venue when the lunch hours come
; (meal-of-hour, drivers/feast-driver.mc), holds the lunch held today at the table he would eat at there
; (table-at, funcs/table-meals.mc), started within the shift, recorded once. His eating there is its
; own act (tasks/eat-task.mc), so it never competes with his work, the shift's; the lunch offers eating
; and conversation among those lunching at it (tables/activity-roles.mc).
; ----------------------------------------------------------------------------

(think work-lunch
  (role ?shift {@self take-part ?shift [k worker]}
    (when (poll (and (eq (meal-of-hour) [k lunch]) (within-venue @self (venue-of ?shift)))))
    (effects
      (bind (table-at @self) ?table)
      (o <occasion-at [k lunch] ?table> {@o held-on (meal-day)}): ?lunch
      (if (unsubstantial (any {?lunch occasion ?}))
          (then (begin-belief {?lunch occasion ?shift}))))))
