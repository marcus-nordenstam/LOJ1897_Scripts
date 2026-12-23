; ----------------------------------------------------------------------------
; tell-gossip-driver - a friend of @self's is in sight (in-sight: woken as he comes into view), and
; @self holds gossip he does not know: @self
; passes it on (tasks/tell-gossip-task.mc), unless he is averse to him (averse-to).
; ----------------------------------------------------------------------------

(driver tell-gossip-driver
  (belief {@self age ?age}
    (role ?friend {@self friend ?friend} <living-human ?friend>
                  (in-sight ?friend)
      (when (and (may-talk-with ?age ?friend) (not (averse-to ?friend))
                 (has-gossip-for ?friend)))
      (declare-utility want (below catch-up))
      (effects (maintain-proposal {@self tell-gossip ?friend} /quit-trying-on-fail
                                  /(cost (pursuit-cost ?friend)))))))
