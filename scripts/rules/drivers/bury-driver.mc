; ----------------------------------------------------------------------------
; burial - a priest discharges the burial an unburied death obliges him to
; (reflexes/obligation-burial-reflex.mc): once the coroner's month has passed, so that a physician could
; examine the body, he buries the most overdue (tasks/bury-task.mc). A solemn office, it is
; ordered above the church service. An obligation left past its grace strains him.
; ----------------------------------------------------------------------------


(driver bury-obligation-driver
  (role ?corpse <obliged-to-bury @self ?corpse ?corpse>
                (select (score (month-number (learned-at {?corpse condition dead}))) (policy argmin))
    (bind (learned-at {?corpse condition dead}) ?learned)
    (when (>= (months-since ?learned) 1))
    (declare-utility obligation (above attend-church-service))
    (effects (maintain-proposal {@self bury ?corpse}))))
