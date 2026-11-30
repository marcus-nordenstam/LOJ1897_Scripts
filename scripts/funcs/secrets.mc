; ----------------------------------------------------------------------------
; secrets.mc - what a man keeps secret and what it costs or relieves him to tell it (Merlin
; docs/plans/deception_plan.md, "The secret", "Where a secret comes from", "The costs"). A secret
; is a belief kept for a ROOT, the belief its motive stands on (set-secret / secret); E and R are
; reckoned toward a listener when they are needed, never stored.
; ----------------------------------------------------------------------------

; The hours on either side of a crime his whereabouts would place him at it.
(define-macro exposes-whereabouts-hours ()  1.0)
; The chance a listener bonded to no officer of the law carries a crime to it.
(define-macro law-reach-unbonded ()         0.5)
; What the whole of a crime's guilt is worth to him unburdened, and the days of carrying it alone
; that make the burden whole.
(define-macro relief-utility ()             300.0)
(define-macro burden-full-days ()           30.0)

; (crime-act ?act) - ?act, a belief, is an act the law punishes.
(define-func crime-act (?act)
  (and (is-belief ?act) (has-facet ?act.label reportable_crime)))

; (lowest-crime ?crime) - no other crime of @self's was done for ?crime: of the acts of one task,
; the most precise one is the crime (strangle, not the kill it was the means of).
(define-func lowest-crime (?crime)
  (bind @true ?lc-lowest)
  (for-each ?lc-other (every {@self (facet-labels reportable_crime) ? /ever})
    (if (and (neq ?lc-other ?crime) (has-cause ?lc-other ?crime))
        (then (bind @false ?lc-lowest) (break))))
  ?lc-lowest)

; (what-exposes ?crime) - every belief of @self's that would expose ?crime, a crime of his: the act
; itself and the acts of his it was done for, what he was doing across it (his whereabouts), what he holds of its
; victim, and what he intended toward him.
(define-func what-exposes (?crime)
  (bind ?crime.target ?we-victim)
  (bind (seconds (exposes-whereabouts-hours) h) ?we-margin)
  (bind (interval (- (start-time ?crime) ?we-margin) (+ (end-time ?crime) ?we-margin)) ?we-span)
  (bind [] ?we-done-for)
  (for-each ?we-act (every {@self (facet-labels reportable_crime) ? /ever})
    (if (and (neq ?we-act ?crime) (has-cause ?crime ?we-act))
        (then (bind (concat ?we-done-for ?we-act) ?we-done-for))))
  (bind (every {@self ? ? /during ?we-span} (where (is-act @o))) ?we-there)
  (cond
    (case (is-object ?we-victim)
      (concat ?crime ?we-done-for ?we-there (every {@self ? ?we-victim /ever})
              (every {@self intent {@self ? ?we-victim} /ever})))
    (else (concat ?crime ?we-done-for ?we-there))))

; (crime-root ?secret) - the crime ?secret, a belief @self keeps secret, is kept for; @nothing when it
; is kept for no crime.
(define-func crime-root (?secret)
  (bind @nothing ?cr-root)
  (for-each ?cr-each (secret ?secret)
    (if (crime-act ?cr-each)
        (then (bind ?cr-each ?cr-root) (break))))
  ?cr-root)

; (crime-penalty ?crime) - what the law brings on @self for ?crime, done or only tried.
(define-func crime-penalty (?crime)
  (bind 0.0 ?cp-penalty)
  (for-each-row crime_penalties [/crime ?cp-label] [/penalty ?cp-done] [/attempted ?cp-tried]
    (if (eq ?crime.label ?cp-label)
        (then (bind (flip (succeeded ?crime) ?cp-done ?cp-tried) ?cp-penalty) (break))))
  ?cp-penalty)

; (law-reach ?listener) - the chance ?listener carries what @self tells him to the law: certain for an
; officer of it, else what @self does not trust him in, times his tie to the law as @self takes it.
(define-func law-reach (?listener)
  (cond
    (case (matches ?listener <a-lawman>) 1.0)
    (else
      (bind (flip (bonded-to-law ?listener) 1.0 (law-reach-unbonded)) ?lr-tie)
      (* (- 1.0 (clamp (stance-band ?listener trust) 0.0 1.0)) ?lr-tie))))

; (bonded-to-law ?listener) - @self takes ?listener to be acquainted with an officer of the law.
(define-func bonded-to-law (?listener)
  (bind @false ?bl-bonded)
  (for-each ?bl-bond (every {?listener (closeness-labels acquaintance) ?})
    (if (matches ?bl-bond.target <a-lawman>)
        (then (bind @true ?bl-bonded) (break))))
  ?bl-bonded)

; (exposure-cost ?secret ?listener) - E: what it costs @self that ?listener knows ?secret, for the
; crime it is kept for - what the law brings on him, times the chance ?listener carries it there.
(define-func exposure-cost (?secret ?listener)
  (bind (crime-root ?secret) ?ec-crime)
  (cond
    (case (unsubstantial ?ec-crime) 0.0)
    (else (* (crime-penalty ?ec-crime) (law-reach ?listener)))))

; (relief ?secret ?listener) - R: what telling ?listener ?secret relieves @self of - the guilt he holds
; for the crime it is kept for, the burden of carrying it (the days, as his nerves bear them),
; and his trust in ?listener.
(define-func relief (?secret ?listener)
  (bind (crime-root ?secret) ?rl-crime)
  (cond
    (case (unsubstantial ?rl-crime) 0.0)
    (else
      (bind (sum-over ?rl-guilt {@self emotion [k guilt] ?rl-crime} (emotion-intensity ?rl-guilt)) ?rl-felt)
      (bind (* /float 1.0 (elapsed /days (start-time ?rl-crime))) ?rl-days)
      (any {@self volatility ?rl-volatility=0.5})
      (any {@self withdrawal ?rl-withdrawal=0.5})
      (bind (* (clamp (/ ?rl-days (burden-full-days)) 0.0 1.0) (/ (+ ?rl-volatility ?rl-withdrawal) 2.0)) ?rl-burden)
      (* (relief-utility) (clamp ?rl-felt 0.0 1.0) ?rl-burden (clamp (stance-band ?listener trust) 0.0 1.0)))))
