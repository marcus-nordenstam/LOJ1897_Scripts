; ----------------------------------------------------------------------------
; say-goodbye ?talk ?line - @self leaves the talk ?talk by saying his leave-taking ?line to it, the one
; way out of a talk (thinks/talk-over-think.mc ends his part on it). Proposed when he is talked out
; (drivers/take-leave-driver.mc), when he would rebuff a man in it (drivers/rebuff-leave-driver.mc),
; when something outbids his attending (tasks/take-talk-spot-task.mc), and when he means to hail
; another while in it (out-of-talk, funcs/preconditions.mc). It is part of the talk it leaves, so a guest
; takes his leave of a talk at a wedding as one of the wedding's talks; standing in for the hail it is
; the precondition of, it is part of what that hail is part of.
; ----------------------------------------------------------------------------

(task {@self say-goodbye ?talk ?line}:?say-goodbye
  (activity ?talk)
  (belief-timeout 5 min)
  (construed-act social-act)
  (tar [k talk] @object)
  (lint-waive task-no-preparation)
  (success-cond (substantial (any {@self SAY (formulaic leave-taking ?..) ?talk /succ /caused_by ?say-goodbye})))
  (try
    (effects (maintain-intent {@self intent {@self SAY ?line ?talk}}))))
