; ----------------------------------------------------------------------------
; classify-secret-crime - FEAR OF EXPOSURE (Merlin docs/plans/deception_plan.md, "Where a secret
; comes from"): a crime @self remembers doing or trying makes a SET of secrets with the crime their
; one root - the act, the acts of his it was done for, his whereabouts across it, what he holds of its
; victim and what he meant toward him (what-exposes, funcs/secrets.mc). A crime he broke off before it
; concluded is no deed (crimes-done). Of the acts of one task the most precise is the crime
; (lowest-crime): the strangling, not the kill it was the means of.
; ----------------------------------------------------------------------------

(think classify-secret-crime
  (role ?victim {@self (flag-labels reportable-crime) ?victim /past}:?crime
                 (not (interrupted ?crime))
    (when (and (lowest-crime ?crime) (unsubstantial (secret ?crime))))
    (effects
      (for-each ?member (what-exposes ?crime)
        (set-secret ?member ?crime)))))

; The hours on either side of a crime his whereabouts would place him at it.
(define-const k-exposes-whereabouts-hours 1.0)

; (lowest-crime ?crime) - no other crime of @self's was done for ?crime: of the acts of one task,
; the most precise one is the crime (strangle, not the kill it was the means of).
(define-func lowest-crime (?crime)
  (bind @true ?lc-lowest)
  (for-each ?lc-other (crimes-done)
    (if (and (neq ?lc-other ?crime) (has-cause ?lc-other ?crime))
        (then (bind @false ?lc-lowest) (break))))
  ?lc-lowest)

; (what-exposes ?crime) - every belief of @self's that would expose ?crime, a crime of his: the act
; itself and the acts of his it was done for, what he was doing across it (his whereabouts), what he holds of its
; victim, what he intended toward him, and what ties a thing of his to him (the weapon that made the wound).
(define-func what-exposes (?crime)
  (bind ?crime.target ?we-victim)
  (bind (seconds k-exposes-whereabouts-hours h) ?we-margin)
  (bind (interval (- (start-time ?crime) ?we-margin) (+ (end-time ?crime) ?we-margin)) ?we-span)
  (bind [] ?we-done-for)
  (for-each ?we-act (crimes-done)
    (if (and (neq ?we-act ?crime) (has-cause ?crime ?we-act))
        (then (bind (concat ?we-done-for ?we-act) ?we-done-for))))
  (bind (doing-during @self ?we-span) ?we-there)
  (cond
    (case (is-object ?we-victim)
      (bind [] ?we-weapon)
      (for-each ?we-tie (every <ever-held ? ? ?we-victim>:@o)
        (if (and (is-object ?we-tie.subject) (substantial (any <owns @self ?we-tie.subject>)))
            (then (bind (concat ?we-weapon ?we-tie) ?we-weapon))))
      (concat ?crime ?we-done-for ?we-there (every <ever-held @self ? ?we-victim>:@o)
              (every {@self intent {@self ? ?we-victim} /ever}) ?we-weapon))
    (else (concat ?crime ?we-done-for ?we-there))))
