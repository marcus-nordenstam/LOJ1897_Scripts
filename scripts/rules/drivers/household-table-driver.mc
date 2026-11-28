; ----------------------------------------------------------------------------
; household-table-driver - a member of a household, holding the duty, keeps its table at home
; over breakfast and supper (tasks/keep-table-task.mc): from the breakfast hour, and from an hour
; before the supper hour for the walk home, until the table rises (table-rise-hour). It bids at the
; top of the errand band: over every want and every other errand, under a working man's shift and
; every other duty.
; ----------------------------------------------------------------------------

(driver household-table-driver
  (role ?household [k household] {@self duty-to ?household keep-table}
    (role ?home {@self home ?home}
      (when (or (hours (household-breakfast-hour) (+ (household-breakfast-hour) (household-table-hours)))
                (hours (- (household-supper-hour) (supper-lead-hours)) (+ (household-supper-hour) (household-table-hours)))))
      (declare-utility errand always-pick)
      (effects (maintain-proposal {@self keep-table ?home})))))
