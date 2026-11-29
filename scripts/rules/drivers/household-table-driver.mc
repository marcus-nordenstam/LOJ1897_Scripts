; ----------------------------------------------------------------------------
; household-table-driver - a member of a household, holding the duty, keeps its table at home
; over the meals it keeps one over (tasks/keep-table-task.mc): from each one's lead, the walk
; home, until it ends and the table rises (table-rise-hour, funcs/meals.mc). It bids at the
; top of the errand band: over every want and every other errand, under a working man's shift and
; every other duty.
; ----------------------------------------------------------------------------

(driver household-table-driver
  (role ?household [k household] {@self duty-to ?household keep-table}
    (role ?home {@self home ?home}
      (role ?meal [k meal] {?meal venue ?home} {?meal held-on ?held-on}
        (when (table-due ?meal ?held-on))
        (declare-utility errand always-pick)
        (effects (maintain-proposal {@self keep-table ?home}))))))
