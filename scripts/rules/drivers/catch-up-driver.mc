; ----------------------------------------------------------------------------
; catch-up-driver - a friend @self notices about him (bbk-room-friend, thinks/notice-friend-think.mc), whom
; he is not caught up with: he holds news for him learned since he last told him his news (news-for,
; funcs/talk.mc). @self catches up with him (tasks/catch-up-task.mc).
; ----------------------------------------------------------------------------

(driver catch-up-driver
  (role ?friend (bb-read-keys @self bbk-room-friend)
    (belief (has-news-for ?friend))
    (declare-utility want)
    (effects (maintain-proposal {@self catch-up ?friend} /quit-trying-on-fail
                                /(cost (pursuit-cost ?friend))))))
