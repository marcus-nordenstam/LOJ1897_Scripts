; ----------------------------------------------------------------------------
; find-out ?fact - @self learns what he wonders, ?fact - a fact clause ({[k supper] held-on ?}), or
; which one a reported man is - by whatever means he has. Asking: a man he takes to be able to tell
; him (could-know: the fact is about him, or he fits its author as the rulebook describes him, or he
; reported the man) and does not take not to know it, one he has met and is talking with or may hail
; (could-ask, funcs/talk.mc), the nearest first, wherever he is, is asked (tasks/inquire-task.mc):
; the say driver seeks him out, finding him first when @self does not know where he is, and hails
; him for the question (drivers/say-driver.mc).
; A man who turns the hail down busy is asked again only once he is seen free (open-to-hail), "I don't
; know" rules him out, and so does a search for him that failed since @self set out to find out
; (sought-in-vain); the next is asked. A man who turned it down for what he had under way owes him a
; hail of his own (owe-hail-back, funcs/talk.mc). It is done when he knows it (found-out), and fails
; once no man is left to ask.
; A man in the talk he is in who could tell him is asked there, first (asking-talk). A conversation act
; whose only arg is what it is about, finding out is a part of the deepest activity he takes part in that
; offers conversation (part-of, funcs/activities.mc): his talk, else the wedding he attends. Asking or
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
  (under conversation)
  (tar @pattern)
  (lint-waive task-no-preparation)
  (success-cond (found-out ?fact))
  ; The man to ask is cast in each rung, never above them, and the last rung is cast on there being
  ; nobody left to ask. One man at a time.
  (preemptive-or
    (try
      (role ?who {?who isa [k human]}
                 (in-talk ?who (asking-talk ?fact))
                 (could-ask ?who ?fact)
                 (select (policy first-match))
        (effects (maintain-proposal {@self inquire ?who (what-inquiry ?who ?fact)}))))
    (try
      (role ?who {?who isa [k human]}
                 (could-ask ?who ?fact)
                 (not (sought-in-vain ?who ?find-out))
                 (select (score (near @self ?who)) (policy argmax unknown-last))
        (effects (maintain-proposal {@self inquire ?who (what-inquiry ?who ?fact)}))))
    (try
      (role -?who {?who isa [k human]}
                  (could-ask ?who ?fact)
                  (not (sought-in-vain ?who ?find-out)))
      (effects (set-outcome ?find-out /fail)))))

; (found-out ?fact) - @self knows what he wondered, ?fact: a fact clause he holds, when it began for an
; episode asked with an @unknown start, or a man he no longer wonders about - he is identified.
(define-func found-out (?fact)
  (cond (case (is-object ?fact) (none {@self wonder ?fact}))
        (case (and (is-clause ?fact) (unknown (start-time ?fact))) (found-when ?fact))
        (else (substantial (any ?fact)))))

; (sought-in-vain ?who ?find-out) - @self searched for ?who and failed to find him since he set out to
; find out by ?find-out.
(define-func sought-in-vain (?who ?find-out)
  (bind (start-time ?find-out) ?began)
  (bind @false ?vain)
  (for-each ?find-person (every {@self find-person ?who ? /fail /ever})
    (if (>= (start-time ?find-person) ?began)
        (then (bind @true ?vain) (break))))
  ?vain)
