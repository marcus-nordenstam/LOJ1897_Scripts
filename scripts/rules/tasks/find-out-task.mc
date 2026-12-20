; ----------------------------------------------------------------------------
; find-out ?fact - @self learns what he wonders, ?fact - a fact content relation ({<his home's supper> held-on
; ?}), or which one a reported man is - by whatever means he has. Asking: one of the men the fact
; brings to mind (who-could-know: it is about him, he told of it, or he fits its author as the
; rulebook describes him), whom he does not take not to know it, one he has met and is talking with or may hail
; (could-ask, funcs/talk.mc), the nearest first, wherever he is, is asked (tasks/inquire-task.mc):
; the say driver seeks him out, finding him first when @self does not know where he is, and hails
; him for the question (drivers/say-driver.mc).
; A man who turns the hail down busy is asked again only once he is seen free (open-to-hail), "I don't
; know" rules him out, and so does a search for him that failed since @self set out to find out
; (sought-in-vain); the next is asked. A man who turned it down for what he had under way owes him a
; hail of his own (owe-hail-back, funcs/talk.mc). It is done when he knows it (found-out), and fails
; once no man is left to ask. A man he asked in the talk they are in, who passed it over, he does not ask
; again there (asked-here): "Who's this Thomas Baker?" is asked once, whatever else is said after it.
; A man in the talk he is in who could tell him is asked there, first (asking-talk). An act a talk allows,
; whose only arg is what it is about, finding out is a part of the deepest activity he takes part in that
; allows it (part-of, funcs/activities.mc): his talk, else the wedding he attends. Asking or
; seeking a man outside it leaves it: the find-out is then weighed against his whole part there until
; the man comes into it. Proposed by want-to-know (drivers/want-to-know-driver.mc).
; ----------------------------------------------------------------------------

; (asking-talk ?fact) - the talk @self finds out ?fact in: the one he is in when a man in it could tell
; him, else none.
(define-func asking-talk (?fact)
  (bind (what-talk @self) ?talk)
  (bind @nothing ?asking)
  (if (substantial ?talk)
      (then
        (for-each ?who (talk-participants ?talk)
          (if (could-ask ?who ?fact)
              (then (bind ?talk ?asking) (break))))))
  ?asking)

(task {@self find-out ?fact}:?find-out
  (belief-timeout 2 h)
  (tar @pattern)
  (lint-waive task-no-preparation)
  (success-cond (found-out ?fact))
  ; The man to ask is cast in each rung, never above them, and the last rung holds when there is
  ; nobody left to ask. One man at a time.
  (preemptive-or
    (try
      (role ?who (who-could-know ?fact)
                 {?who isa human}
                 (in-talk ?who (asking-talk ?fact))
                 (could-ask ?who ?fact)
                 (not (asked-here ?who ?find-out))
                 (select (policy first-match))
        (effects (maintain-proposal {@self inquire ?who (what-inquiry ?who ?fact)}))))
    (try
      (role ?who (who-could-know ?fact)
                 {?who isa human}
                 (could-ask ?who ?fact)
                 (not (sought-in-vain ?who ?find-out))
                 (not (asked-here ?who ?find-out))
                 (select (score (near @self ?who)) (policy argmax unknown-last))
        (effects (maintain-proposal {@self inquire ?who (what-inquiry ?who ?fact)}))))
    (try
      (when (poll (none-to-ask ?fact ?find-out)))
      (effects (set-outcome ?find-out /fail)))))

; (none-to-ask ?fact ?find-out) - nobody the fact ?fact brings to mind is left for @self to ask: none
; he could ask whom he has not sought in vain since he set out on the find-out ?find-out.
(define-func none-to-ask (?fact ?find-out)
  (bind @true ?none)
  (for-each ?who (who-could-know ?fact)
    (if (and (is-a ?who human) (could-ask ?who ?fact) (not (sought-in-vain ?who ?find-out)))
        (then (bind @false ?none) (break))))
  ?none)

; (asked-here ?who ?find-out) - @self asked ?who for the find-out ?find-out in the talk they are in now.
(define-func asked-here (?who ?find-out)
  (bind @false ?asked)
  (for-each ?inquire (every {@self inquire ?who ? /ever /(caused-by ?find-out)})
    (if (asked-in-our-talk ?who ?inquire) (then (bind @true ?asked) (break))))
  ?asked)

; (found-out ?fact) - @self knows what he wondered, ?fact: a fact content relation he holds, when it began for an
; episode asked with an @unknown start, or a man he no longer wonders about - he is identified.
(define-func found-out (?fact)
  (cond (case (is-object ?fact) (none {@self wonder ?fact}))
        (case (and (is-content-relation ?fact) (unknown (start-time ?fact))) (found-when ?fact))
        (else (substantial (any ?fact)))))
