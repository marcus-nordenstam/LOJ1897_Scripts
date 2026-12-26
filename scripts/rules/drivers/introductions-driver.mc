; ----------------------------------------------------------------------------
; Introductions, pursued. An intent to introduce two people to each other
; ({@self intent {@self introduce ?a ?b}}) comes from a birth: a mother makes the newborn known to
; its father and to each of her other children (tasks/give-birth-task.mc). While she does not know
; where ?b is and is not introducing them she looks for him; a search that finds him nowhere leaves the
; intent standing until she next places him, and the introduction is then the task's
; (tasks/introduce-task.mc).
; ----------------------------------------------------------------------------

(driver {@self intent {@self introduce ?a ?b}}:?intent
  (preemptive-or
    (try
      (belief -{@self introduce ?a ?b}
        (belief (not (placed ?b)))
        (effects (maintain-proposal {@self find-person ?b @nothing} /quit-trying-on-fail))))
    (try
      (effects (maintain-proposal {@self introduce ?a ?b})))))
