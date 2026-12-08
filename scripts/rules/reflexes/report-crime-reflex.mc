; ----------------------------------------------------------------------------
; report-crime - a man who comes upon a crime owes its report to the law (tasks/report-crime-task.mc,
; drivers/report-crime-obligation-driver.mc): finding a man dead whom he did not kill, he owes the
; report of him, and making it discharges it. Whoever else learns of it owes nothing by this.
; ----------------------------------------------------------------------------

(reflex {@self DISCOVER ?dead /ever}:?DISCOVER
  (lint-waive reflex-duplicate-pattern)
  (when (and (substantial (any {?dead condition [k dead]}))
             (not (killed-by-self ?dead))
             (none {@self obligation {@self report-crime ?dead} ?dead})
             (none {@self report-crime ?dead /succ /ever})))
  (effects (begin-belief {@self obligation {@self report-crime ?dead} ?dead /caused_by ?DISCOVER})))

(reflex {@self report-crime ?dead /succ}
  (when {@self obligation {@self report-crime ?dead} ?dead})
  (effects (end-belief {@self obligation {@self report-crime ?dead} ?dead})))
