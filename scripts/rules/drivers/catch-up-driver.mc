; ----------------------------------------------------------------------------
; catch-up-driver - a friend of @self's is here, or in a talk with him, and @self has news he does
; not know, or @self is lonely and has not talked for k-catch-up-interval-days with a man here he
; knows, friend or acquaintance: @self catches up with him (tasks/catch-up-task.mc). A catch-up under way is held until it concludes:
; telling the last of the news is when it asks his. In a talk with him he has not caught up yet -
; outbid while he was at it - he still wants to. In a talk with him is talking with him
; (in-same-talk): a friend only hailed onto its board holds no part in it yet. Never a man he is
; averse to (averse-to).
; ----------------------------------------------------------------------------


(driver catch-up-driver
  (belief {@self age ?age}
    (role ?friend {@self (labels-named-under [k friend-ties]) ?friend} {?friend isa [k human], condition [k alive]}
                  (or (spatial ?friend co-located @self) (in-same-talk @self ?friend))
      (when (and (may-talk-with ?age ?friend) (not (averse-to ?friend))))
      (declare-utility want)
      (preemptive-or
        (try
          (when (not (empty (news-for ?friend))))
          (effects (maintain-proposal {@self catch-up ?friend} /quit-trying-on-fail
                                      [/cost (pursuit-cost ?friend)])))
        (try
          (when (or (substantial (any {@self catch-up ?friend}))
                    (and (in-same-talk @self ?friend) (not (caught-up ?friend)))))
          (effects (maintain-proposal {@self catch-up ?friend} /quit-trying-on-fail
                                      [/cost (pursuit-cost ?friend)])))))))

(driver lonely-catch-up-driver
  (belief {@self company [k lonely|isolated]}
              {@self age ?age}
    (role ?friend {@self (labels-named-under [k acquaintance-ties]) ?friend} {?friend isa [k human], condition [k alive]}
                  (spatial ?friend co-located @self)
      (when (and (may-talk-with ?age ?friend) (not (averse-to ?friend))
                 (not (talked-within ?friend k-catch-up-interval-days))))
      (declare-utility want)
      (effects (maintain-proposal {@self catch-up ?friend} /quit-trying-on-fail
                                  [/cost (pursuit-cost ?friend)])))))

; Days after talking with a man before loneliness sends @self to him again.
(define-const k-catch-up-interval-days 1)
