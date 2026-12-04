; ----------------------------------------------------------------------------
; get-acquainted ?other - @self gets to know a man: he asks his name, then what he does, each only
; while he does not know it (tasks/inquire-task.mc) - the say driver seeks him out and hails him for
; the first question unless they are talking already (drivers/say-driver.mc). Unpresented, both
; are asked in one line. He tells nothing of himself: what ?other learns of him, ?other asks in his own
; get-acquainted. Done when he knows both; a man who turns the hail down ends it /fail. Proposed by
; get-acquainted-driver (drivers/get-acquainted-driver.mc). It is part of what its hail would be part of
; (hail-within, tasks/hail-task.mc): a guest getting to know a fellow guest does it within the wedding,
; the barman getting to know a customer within his shift.
; ----------------------------------------------------------------------------

(task {@self get-acquainted ?other}:?get-acquainted
  (activity (hail-within ?other))
  (belief-timeout 15 min)
  (construed-act social-act chat-act)
  (tar @excl [k human] @object)
  (lint-waive task-no-preparation)
  (success-cond (knows-name-and-job ?other))
  (preemptive-or
    (try
      (lod presented)
      (effects (maintain-proposal {@self inquire ?other (acquaint-inquiry ?other @false)})))
    (try
      (lod unpresented)
      (effects (maintain-proposal {@self inquire ?other (acquaint-inquiry ?other @true)})))))
