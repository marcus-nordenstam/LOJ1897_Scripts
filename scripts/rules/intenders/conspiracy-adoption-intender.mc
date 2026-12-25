; ----------------------------------------------------------------------------
; conspiracy-adoption - taking up a murder another man intends, learned by being told.
;
; hire-assassin (tasks/hire-assassin-task.mc) tells the man it solicits the instigator's
; intent, {<instigator> intent kill <victim>}, which he adopts in his own mind. THIS rule is
; the decision to comply: he desires the instigator (attraction band >= 2) and is dark
; enough, so he takes on the accomplice bond and an intent of his own to kill the victim,
; caused by that bond - both sourced to what he was TOLD, never to a cross-mind mint.
; ----------------------------------------------------------------------------


(intender conspiracy-adoption
  (cooldown 1 m try-once)
  (rng-stream perpetration)
  (belief ?desire {@self desire|crave ?instigator}:?desire
              {@self psychopathy ?psychopathy}
    (bind (killing-intended-by ?instigator) ?their-intent)
    (when (is-belief ?their-intent)
          (believed-alive ?instigator))
    (when (and (>= (stance-band ?instigator attraction) 2.0)
               (latch-eval (chance ?psychopathy))))
    (declare-utility want)
    (effects
      (bind ?their-intent.target ?killing)
      (bind ?killing.target ?victim)
      (begin-belief {@self accomplice ?instigator ?their-intent}): ?accomplice
      (maintain-intent {@self intent {@self kill ?victim}} /(caused-by ?accomplice)))))

; (killing-intended-by ?instigator) - the belief that ?instigator means to kill a living man other than
; @self, or @nothing.
(define-func killing-intended-by (?instigator)
  (bind @nothing ?found)
  (for-each ?intended (every {?instigator intent {?instigator kill ?}})
    (bind ?intended.target ?killing)
    (bind ?killing.target ?victim)
    (if (and (neq ?victim @self) (believed-alive ?victim))
        (then (bind ?intended ?found) (break))))
  ?found)
