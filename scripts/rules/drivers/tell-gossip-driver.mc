; ----------------------------------------------------------------------------
; tell-gossip-driver - a friend of @self's is here, and @self holds gossip he does not know: @self
; passes it on (tasks/tell-gossip-task.mc), unless he is averse to him (averse-to).
; ----------------------------------------------------------------------------

(driver tell-gossip-driver
  (belief {@self age ?age}
    (role ?friend {@self (labels-named-under [k friend-ties]) ?friend} {?friend isa [k human], condition [k alive]}
                  (spatial ?friend co-located @self)
      (when (and (>= ?age k-talk-age) (may-talk-with ?age ?friend) (not (averse-to ?friend))
                 (substantial (gossip-for ?friend))))
      (declare-utility want (below catch-up))
      (effects (maintain-proposal {@self tell-gossip ?friend} /quit-trying-on-fail
                                  [/cost (pursuit-cost ?friend)])))))
