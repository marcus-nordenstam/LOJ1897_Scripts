; ----------------------------------------------------------------------------
; say-goodbye ?talk ?for - @self takes his leave of the talk ?talk by saying his goodbye to it, the one
; way out of a talk (thinks/talk-over-think.mc ends his part on it). It is the first step of ?for, the act
; that has outbid his part in the talk: that act waits while he is in it, and this is proposed as its
; preparation (/leave-act, funcs/activities.mc), riding its price and never competing with it; should
; another act outbid his part before the line begins, the goodbye is that act's instead. ?for @nothing,
; he leaves for nothing in particular: he is talked out (drivers/take-leave-driver.mc) or turns his back
; on one in it he is averse to (drivers/rebuff-leave-driver.mc). Its line is chosen as he says it (leave-line, funcs/talk.mc), and
; with nobody left in the talk to hear it, or his leave of it taken, there is no line to say and it has
; succeeded (leave-due). A man in it who offered him a gift is heard out first (gift-unanswered-in,
; funcs/exchange.mc).
; ----------------------------------------------------------------------------

(task {@self say-goodbye ?talk ?for}:?say-goodbye
  (belief-timeout 5 min)
  (construed-act social-act)
  (tar [k talk] @object)
  (aux @pattern)
  (lint-waive task-no-preparation)
  (success-cond (or (substantial (any {@self SAY (formulaic leave-taking ?..) ?talk /succ /caused_by ?say-goodbye}))
                    (substantial (any {@self SAY (formulaic rebuff-leave-taking ?..) ?talk /succ /caused_by ?say-goodbye}))
                    (not (leave-due ?talk))))
  (try
    (when (not (gift-unanswered-in ?talk)))
    (bind (leave-line ?say-goodbye ?for ?talk) ?line)
    (effects (maintain-intent {@self intent {@self SAY ?line ?talk}}))))
