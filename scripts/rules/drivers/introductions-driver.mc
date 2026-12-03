; ----------------------------------------------------------------------------
; Introductions, pursued. An intent to introduce two people to each other
; ({@self intent {@self introduce ?a ?b}}) comes from a birth: a mother makes the newborn known to
; its father and to each of her other children (tasks/give-birth-task.mc). The introduction is an
; errand of minutes, its bringing together the task's own (tasks/introduce-task.mc).
; ----------------------------------------------------------------------------

(driver {@self intent {@self introduce ?a ?b}}:?intent
  (effects (maintain-proposal {@self introduce ?a ?b})))
