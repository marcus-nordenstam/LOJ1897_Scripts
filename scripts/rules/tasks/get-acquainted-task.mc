; ----------------------------------------------------------------------------
; get-acquainted ?other - @self gets to know a man: he asks his name, then what he does, then what he
; likes to do, each only while he does not know it (tasks/inquire-task.mc) - the say driver seeks him out and hails him for
; the first question unless they are talking already (drivers/say-driver.mc). Unpresented, both
; are asked in one line. He tells nothing of himself: what ?other learns of him, ?other asks in his own
; get-acquainted, and an interest the two share warms each (reflexes/common-ground-reflex.mc). Done when he
; knows all three; a man who turns the hail down ends it /fail. Proposed by
; get-acquainted-driver (drivers/get-acquainted-driver.mc). An act a talk allows, it is a part of the
; deepest activity allowing it that the two take part in (part-of, funcs/activities.mc): a
; guest getting to know a fellow guest does it within the wedding, the barman a customer within his shift.
; ----------------------------------------------------------------------------

(task {@self get-acquainted ?other}:?get-acquainted
  (belief-timeout 15 min)
  (construed-act social-act chat-act)
  (tar @excl ^human)
  (lint-waive task-no-preparation)
  (success-cond (knows-name-job-interests ?other))
  (preemptive-or
    (try
      (lod presented)
      (bind ?question (acquaint-inquiry ?other @false))
      (effects (maintain-proposal {@self inquire ?other ?question})))
    (try
      (lod unpresented)
      (bind ?question (acquaint-inquiry ?other @true))
      (effects (maintain-proposal {@self inquire ?other ?question})))))
