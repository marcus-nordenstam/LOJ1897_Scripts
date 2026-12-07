; ----------------------------------------------------------------------------
; say-goodbye ?talk ?for - @self takes his leave of the talk ?talk by saying his goodbye to it. It ends
; nothing: his part ends by the lull or as the act that outbid it begins (thinks/talk-over-think.mc),
; and a goodbye that fails holds nobody (took-leave-of, funcs/talk.mc). It is the first step of ?for, the act
; that has outbid his part in the talk: that act waits while he is in it, and this is proposed as its
; preparation (/leave-act, funcs/activities.mc), riding its price and never competing with it; should
; another act outbid his part before the line begins, the goodbye is that act's instead. ?for @nothing,
; he leaves for nothing in particular: the talk has fallen quiet (drivers/take-leave-driver.mc). Its line
; is chosen as he says it (leave-line, funcs/talk.mc), and
; with nobody left in the talk to hear it, or his leave of it taken, there is no line to say and it has
; succeeded (leave-due). A man in it who offered him a gift is heard out first (gift-unanswered-in,
; funcs/exchange.mc). His goodbye answers the goodbyes said to the talk before it (settle-goodbyes-owed),
; and a goodbye for nothing is moot once another has said his: he bids that one goodbye back instead.
; ----------------------------------------------------------------------------

(task {@self say-goodbye ?talk ?for}:?say-goodbye
  (belief-timeout 5 min)
  (construed-act social-act)
  (tar [k talk] @object)
  (aux @pattern)
  (lint-waive task-no-preparation)
  (cease (if (took-leave ?talk (any {?talk participant @self})) (then (settle-goodbyes-owed ?talk))))
  (success-cond (or (substantial (any {@self SAY (formulaic leave-taking ?..) ?talk /succ /caused_by ?say-goodbye}))
                    (substantial (any {@self SAY (formulaic rebuff-leave-taking ?..) ?talk /succ /caused_by ?say-goodbye}))
                    (not (leave-due ?talk))
                    (and (unsubstantial ?for) (goodbye-heard-in ?talk))))
  (try
    (when (not (gift-unanswered-in ?talk)))
    (bind (leave-line ?say-goodbye ?for ?talk) ?line)
    (effects (maintain-intent {@self intent {@self SAY ?line ?talk}}))))

; (settle-goodbyes-owed ?talk) - the goodbyes others said to ?talk that @self owed a goodbye back are
; answered by his own: no record of them says he owes one any more.
(define-func settle-goodbyes-owed (?talk)
  (for-each ?line (bb-public-read-keys ?talk bbk-line (/reply owed))
    (if (and (neq ?line.subject @self) (eq ?line.auxiliary ?talk))
        (then (reply-settled ?line.subject ?line)))))

; (goodbye-heard-in ?talk) - another man in ?talk has said his leave-taking in it since @self took his part.
(define-func goodbye-heard-in (?talk)
  (bind (any {?talk participant @self}) ?part)
  (bind @false ?heard)
  (if (is-belief ?part)
      (then (for-each ?line (bb-public-read-keys ?talk bbk-line)
              (if (and (neq ?line.subject @self) (leave-taking-line ?line.target) (happened-since ?line ?part))
                  (then (bind @true ?heard) (break))))))
  ?heard)
