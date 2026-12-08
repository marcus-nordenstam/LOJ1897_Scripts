; ----------------------------------------------------------------------------
; burial - a priest discharges the burial an unburied death obliges him to
; (reflexes/obligation-burial-reflex.mc): once the coroner's month has passed, so that a physician could
; examine the body, he buries the most overdue (tasks/bury-task.mc). A solemn office, it is
; ordered above the church service. An obligation left past its grace weighs on him: a light guilt
; over the duty lapsed.
; ----------------------------------------------------------------------------


(think burial-lapsed
  (role ?corpse {@self obligation {@self bury ?corpse} ?corpse}:?obligation
    (when (>= (elapsed /days ?obligation) k-burial-grace-days))
    (effects (feel [k guilt] ?obligation k-lapsed-duty-weight @false k-lapsed-duty-hours @nothing
                   ?obligation @nothing))))

; Days a priest may leave a body he knows of unburied, the coroner's month included, before
; his obligation to bury it weighs on him.
(define-const k-burial-grace-days 90)
