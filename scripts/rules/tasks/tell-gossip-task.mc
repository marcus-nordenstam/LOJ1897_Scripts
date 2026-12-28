; ----------------------------------------------------------------------------
; tell-gossip ?friend - @self passes on to a friend gossip he holds that the friend does not know
; (gossip-for, funcs/talk.mc) - the say driver seeks him out and hails him for the line unless they are
; talking (drivers/say-driver.mc). Done when he has said it, whatever more he holds, or when there is
; none left for him; a friend who turns the hail down ends it /fail. Proposed by tell-gossip-driver
; (drivers/tell-gossip-driver.mc).
; ----------------------------------------------------------------------------

(task {@self tell-gossip ?friend}:?tell-gossip
  (belief-timeout 15 min)
  (construed-act social-act chat-act)
  (tar @excl ^human)
  (lint-waive task-no-preparation)
  (success-cond (or (substantial (any {@self SAY (msg ?..) ?friend /succ /(caused-by ?tell-gossip)}))
                    (not (has-gossip-for ?friend))))
  (stable-or
    (try
      (lod presented)
      (bind ?heard (initially (head (gossip-for ?friend))))
      (effects (maintain-intent {@self intent {@self SAY (msg /utterable /tidings ?heard) ?friend}})))
    (try
      (lod unpresented)
      (bind ?gossip-items (initially (gossip-for ?friend)))
      (when (not (empty ?gossip-items)))
      (bind ?gossip-line (set-msg-rider (with-sentences (msg /utterable /tidings) ?gossip-items) /(telling account)))
      (effects
        (maintain-intent {@self intent {@self SAY ?gossip-line ?friend}})))))
