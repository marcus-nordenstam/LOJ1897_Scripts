; ----------------------------------------------------------------------------
; Introductions, pursued. An intent to introduce two people to each other
; ({@self intent {@self introduce ?a ?b}}) comes from a birth: a mother makes the newborn known to
; its father and to each of her other children (tasks/give-birth-task.mc). It is OPPORTUNISTIC:
; nobody is fetched or sought out - when both are with @self and she sees them there now, she
; introduces them (tasks/introduce-task.mc): an introduction is the three of them together. Begun, not maintained: co-presence decides whether she says it, and
; once said it is done, whoever walks off as she finishes.
; ----------------------------------------------------------------------------

(driver {@self intent {@self introduce ?a ?b}}:?intent
  (belief (spatial ?a co-located @self)
          (spatial ?b co-located @self)
    (when (and (visible ?a) (visible ?b)))
    (lint-waive begin-proposal)
    (effects (begin-proposal {@self introduce ?a ?b}))))
