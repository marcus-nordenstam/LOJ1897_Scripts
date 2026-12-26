; ----------------------------------------------------------------------------
; tell-gossip ?friend - @self passes on to a friend each piece of gossip he holds that the friend
; does not know (gossip-for, funcs/talk.mc) - the say driver seeks him out and hails him for the
; first line unless they are talking (drivers/say-driver.mc).
; Done when there is none left for him; a friend who turns the hail down ends it /fail. Proposed
; by tell-gossip-driver (drivers/tell-gossip-driver.mc).
; ----------------------------------------------------------------------------

(task {@self tell-gossip ?friend}:?tell-gossip
  (belief-timeout 15 min)
  (construed-act social-act chat-act)
  (tar @excl ^human)
  (lint-waive task-no-preparation)
  (success-cond (not (has-gossip-for ?friend)))
  (stable-or
    (try
      (lod presented)
      (bind (head (gossip-for ?friend)) ?heard)
      (latch-eval (substantial ?heard))
      (effects (maintain-intent {@self intent {@self SAY (msg /utterable /tidings ?heard) ?friend}})))
    (try
      (lod unpresented)
      (bind (gossip-for ?friend) ?gossip-items)
      (latch-eval (not (empty ?gossip-items)))
      (bind (set-msg-rider (with-sentences (msg /utterable /tidings) ?gossip-items) /(telling account))
            ?gossip-line)
      (effects
        (maintain-intent {@self intent {@self SAY ?gossip-line ?friend}})))))
