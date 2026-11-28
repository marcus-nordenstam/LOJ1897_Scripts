; ----------------------------------------------------------------------------
; leave-talk ?talk - @self leaves the talk he is in, so as to hail another from outside it: the achieve of
; the hail's out-of-talk (funcs/preconditions.mc). Within no talk, it competes with his part in ?talk at
; the bid of the hail it stands in for, so it wins only when the hail is keener than his reasons to stay
; (drivers/stay-in-talk-driver.mc); outbid, his presence's closing says what draws him away and ends his
; part (tasks/maintain-social-presence-task.mc), which is this task done.
; ----------------------------------------------------------------------------

(task {@self leave-talk ?talk}:?leave-talk
  (belief-timeout 10 min)
  (construed-act social-act)
  (category social (scope @nothing))
  (tar [k talk] @object)
  (preemptive-or
    (try
      (belief -{?talk participant @self}
        (effects (set-outcome ?leave-talk /succ))))))
