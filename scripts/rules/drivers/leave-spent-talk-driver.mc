; ----------------------------------------------------------------------------
; leave-spent-talk - @self holds his part in a talk he has had and that holds nothing more for him: he
; has spoken in it (spoke-in), nothing more is left to say there (talked-out) and nobody in it is one
; whose hail obliges him, and no presence of his is in it, since whatever else he was doing held his
; body while he talked (tasks/maintain-social-presence-task.mc). No presence is withdrawn to say his
; goodbye, so he leaves it as an act of his own (tasks/leave-talk-task.mc).
; ----------------------------------------------------------------------------

(driver leave-spent-talk-driver
  (role ?talk {?talk participant @self}:?part -{@self maintain-social-presence ?talk}
    (when (and (in-talk @self ?talk)
               (other-participant-in ?talk)
               (spoke-in ?talk ?part)
               (talked-out ?talk ?part)
               (not (obliged-in-talk ?talk))))
    (declare-utility want default)
    (effects (maintain-proposal {@self leave-talk ?talk}))))
