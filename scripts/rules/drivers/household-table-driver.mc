; ----------------------------------------------------------------------------
; household-table-driver - a member of a household, holding the duty, attends each meal it keeps
; a table over (tasks/attend-task.mc): at its table, from its lead, the walk home, until it ends
; (table-due, funcs/meals.mc). It bids at the top of the errand band: over every want and every
; other errand, under a working man's shift and every other duty.
; ----------------------------------------------------------------------------

(driver household-table-driver
  (role ?household [k household] {@self duty-to ?household attend}
    (role ?home {@self home ?home}
      (role ?meal [k meal] {?meal venue ?home} {?meal held-on ?held-on}
        (when (table-due ?meal ?held-on))
        (declare-utility errand always-pick)
        (effects (maintain-proposal {@self attend ?meal} [/activity ?meal]))))))

; (meal-tabled ?meal) - the household keeps its table over ?meal.
(define-func meal-tabled (?meal)
  (bind @false ?mtb-tabled)
  (for-each-row household_meals [/meal ?mtb-kind] [/table ?mtb-each]
    (if (is-a ?meal ?mtb-kind)
        (then (bind ?mtb-each ?mtb-tabled) (break))))
  ?mtb-tabled)

; (table-due ?meal ?held-on) - the household keeps its table over ?meal, held on ?held-on, now.
(define-func table-due (?meal ?held-on)
  (and (due ?held-on (meal-lead ?meal) 0) (meal-tabled ?meal)))
