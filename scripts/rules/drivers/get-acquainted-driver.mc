; ----------------------------------------------------------------------------
; get-acquainted-driver - an acquaintance of @self's who is not yet a friend is here, and there is
; something about himself @self has not told him: @self gets to know him (tasks/
; get-acquainted-task.mc). One at a time: task selection weighs each such man he sees, and the one
; getting to know has the most utility to him goes first - not the nearest, which changes with every
; step he takes. Only a man open to his hail (open-to-hail): one who
; turned his hail down is let be while he is in a talk; one another man is hailing waits his turn in
; the task's own claim. Seen to start, he need not stay in sight while @self walks to him.
; ----------------------------------------------------------------------------

(driver get-acquainted-driver
  (cooldown 1 d try-until-succ)
  (belief {@self age ?age}
    (role ?other {@self acquaintance ?other} -{@self (closeness-labels friend-closeness) ?other}
                 {?other isa [k human], condition [k alive]}
                 (or (in-same-talk @self ?other)
                     (and (or (visible ?other) {@self get-acquainted ?other}) (open-to-hail ?other)))
                 (substantial (disclosure-for ?other))
      (when (>= ?age 12))
      (declare-utility want (below tell-gossip))
      (effects (maintain-proposal {@self get-acquainted ?other} /quit-trying-on-fail
                                  [/cost (pursuit-cost ?other)])))))
