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
    (bind ?their-intent (killing-intended-by ?instigator))
    (belief (is-belief ?their-intent)
            (believed-alive ?instigator))
    (belief (>= (stance-band ?instigator attraction) 2.0))
    (chance ?psychopathy)
    (declare-utility want)
    (effects
      (bind ?killing ?their-intent.target)
      (bind ?victim ?killing.target)
      (begin-belief {@self accomplice ?instigator ?their-intent}): ?accomplice
      (maintain-intent {@self intent {@self kill ?victim}} /(caused-by ?accomplice)))))

; (killing-intended-by ?instigator) - the belief that ?instigator means to kill a living man other than
; @self, or @nothing.
(define-func killing-intended-by (?instigator)
  (bind ?found @nothing)
  (for-each ?intended (every {?instigator intent {?instigator kill ?}})
    (bind ?killing ?intended.target)
    (bind ?victim ?killing.target)
    (if (and (neq ?victim @self) (believed-alive ?victim))
        (then (bind ?found ?intended) (break))))
  ?found)
