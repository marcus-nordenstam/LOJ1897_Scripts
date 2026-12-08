; ----------------------------------------------------------------------------
; report-crime-obligation - a man who owes the report of a crime he came upon
; (reflexes/report-crime-reflex.mc) makes it (tasks/report-crime-task.mc).
; ----------------------------------------------------------------------------

(driver report-crime-obligation-driver
  (role ?focus {@self obligation {@self report-crime ?focus} ?focus}
    (declare-utility obligation)
    (effects (maintain-proposal {@self report-crime ?focus}))))
