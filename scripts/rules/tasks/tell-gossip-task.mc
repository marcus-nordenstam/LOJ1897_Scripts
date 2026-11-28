; ----------------------------------------------------------------------------
; tell-gossip ?friend - @self passes on to a friend each piece of gossip he holds that the friend
; does not know (gossip-for, funcs/talk.mc), hailing him first unless they are talking.
; Done when there is none left for him; a friend who turns the hail down ends it /fail. Proposed
; by tell-gossip-driver (drivers/tell-gossip-driver.mc).
; ----------------------------------------------------------------------------

(task {@self tell-gossip ?friend}:?tell-gossip
  (belief-timeout 15 min)
  (construed-act social-act)
  (tar @excl [k human] @object)
  (lint-waive task-no-preparation)
  (category social (scope (talk-between ?friend)))
  (hosts reply enter-talk)
  (success-cond (unsubstantial (gossip-for ?friend)))
  (stable-or
    (try
      (when (not (in-same-talk @self ?friend)) (poll (claim-hailable ?friend)))
      (effects (maintain-proposal {@self hail ?friend})))
    (try
      (lod presented)
      (belief ?gossip {@self gossip ?heard}:?gossip
                  (gossip-worthy-for ?heard ?friend)
                  (select (policy first-match))
        (when (in-same-talk @self ?friend))
        (effects (maintain-intent {@self intent {@self SAY (msg /utterable /tidings [] ?heard) ?friend}}))))
    (try
      (lod unpresented)
      (belief-list ?gossip-items {@self gossip ?heard}:?gossip
                   (gossip-worthy-for ?heard ?friend)
        (when (in-same-talk @self ?friend))
        (effects
          (maintain-intent {@self intent {@self SAY (msg /utterable /tidings [] ?gossip-items.target) ?friend}}))))))
