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
        (effects (maintain-proposal {@self attend ?meal}))))))
