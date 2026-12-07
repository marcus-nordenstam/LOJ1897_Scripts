; ----------------------------------------------------------------------------
; catch-up-driver - a friend of @self's is here, or in a talk with him, and @self is not caught up with him:
; he holds news for him learned since he last told him his news (news-for, funcs/talk.mc). @self catches up
; with him (tasks/catch-up-task.mc). In a talk with him is talking with him (in-same-talk): a friend only
; hailed onto its board holds no part in it yet. Never a man he is averse to (averse-to).
; ----------------------------------------------------------------------------


(driver catch-up-driver
  (belief {@self age ?age}
    (role ?friend {@self (labels-named-under [k friend-ties]) ?friend} {?friend isa [k human], condition [k alive]}
                  (or (spatial ?friend co-located @self) (in-same-talk @self ?friend))
      (when (and (may-talk-with ?age ?friend) (not (averse-to ?friend))
                 (not (empty (news-for ?friend)))))
      (declare-utility want)
      (effects (maintain-proposal {@self catch-up ?friend} /quit-trying-on-fail
                                  [/cost (pursuit-cost ?friend)])))))
