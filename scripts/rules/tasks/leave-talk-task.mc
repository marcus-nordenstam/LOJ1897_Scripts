; ----------------------------------------------------------------------------
; leave-talk ?talk - @self leaves the talk he is in: so as to hail another from outside it, the achieve of
; the hail's out-of-talk (funcs/preconditions.mc), or because it holds nothing more for him
; (drivers/leave-spent-talk-driver.mc). Within no talk, it competes with his part in ?talk at the bid of
; whatever proposed it, so it wins only when that is keener than his reasons to stay
; (drivers/stay-in-talk-driver.mc); outbid, his presence's closing says what draws him away and ends his
; part (tasks/maintain-social-presence-task.mc), which is this task done. With no presence of his in the
; talk, nothing else says his goodbye: presented and with anyone left to hear it, he says it himself,
; and then ends his part.
; ----------------------------------------------------------------------------

; (said-leave-taking ?talk) - ?talk's log holds a line of @self's to the talk as a whole: his goodbye.
(define-func said-leave-taking (?talk)
  (bind @false ?said)
  (for-each ?line (bb-public-read-keys ?talk bbk-line)
    (if (and (eq ?line.subject @self) (eq ?line.auxiliary ?talk))
        (then (bind @true ?said) (break))))
  ?said)

(task {@self leave-talk ?talk}:?leave-talk
  (belief-timeout 10 min)
  (construed-act social-act)
  (category social (scope @nothing))
  (tar [k talk] @object)
  (preemptive-or
    (try
      (belief -{?talk participant @self}
        (effects (set-outcome ?leave-talk /succ))))
    (try
      (lod presented)
      (belief -{@self maintain-social-presence ?talk}
        (when (in-talk @self ?talk) (other-participant-in ?talk) (not (said-leave-taking ?talk)))
        (effects (maintain-intent {@self intent {@self SAY (formulaic [] leave-taking bye) ?talk}}))))
    (try
      (lod presented)
      (belief -{@self maintain-social-presence ?talk}
        (when (in-talk @self ?talk) (or (not (other-participant-in ?talk)) (said-leave-taking ?talk)))
        (effects (clear-participant ?talk))))
    (try
      (lod unpresented)
      (belief -{@self maintain-social-presence ?talk}
        (when (in-talk @self ?talk))
        (effects (clear-participant ?talk))))))
