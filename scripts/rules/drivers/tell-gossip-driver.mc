; ----------------------------------------------------------------------------
; tell-gossip-driver - a friend @self notices about him (bbk-room-friend, thinks/notice-friend-think.mc) does
; not know some gossip @self holds: he passes it on (tasks/tell-gossip-task.mc), to one friend once a day
; at most (gossiped-lately, funcs/talk.mc).
; ----------------------------------------------------------------------------

(driver tell-gossip-driver
  (role ?friend (bb-read-keys @self bbk-room-friend)
    (belief (has-gossip-for ?friend) (not (gossiped-lately ?friend)))
    (declare-utility want (below catch-up))
    (effects (maintain-proposal {@self tell-gossip ?friend} /quit-trying-on-fail
                                /(cost (pursuit-cost ?friend))))))
