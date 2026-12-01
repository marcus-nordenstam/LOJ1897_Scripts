; ----------------------------------------------------------------------------
; secrets.mc - what a man keeps secret and what it costs or relieves him to tell it (Merlin
; docs/plans/deception_plan.md, "The secret", "Where a secret comes from", "The costs"). A secret
; is a belief kept for a ROOT, the belief its motive stands on (set-secret / secret); E and R are
; reckoned toward a listener when they are needed, never stored.
; ----------------------------------------------------------------------------

; The chance a listener bonded to no officer of the law carries a crime to it.
(define-const k-law-reach-unbonded 0.5)
; What the whole of a crime's guilt is worth to him unburdened, and the days of carrying it alone
; that make the burden whole.
(define-const k-relief-utility 300.0)
(define-const k-burden-full-days 30.0)
; What a man he holds dearest learning a thing kept from him costs, and the chance a listener carries
; it to such a man: one who knows him, one who does not.
(define-const k-shame-utility 200.0)
(define-const k-shame-passed-known 0.3)
(define-const k-shame-passed-unknown 0.05)

; (crime-act ?act) - ?act, a belief, is an act the law punishes.
(define-func crime-act (?act)
  (and (is-belief ?act) (has-facet ?act.label reportable_crime)))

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
    (case (law-officer ?listener) 1.0)
    (else
      (bind (flip (bonded-to-law ?listener) 1.0 k-law-reach-unbonded) ?lr-tie)
      (* (- 1.0 (clamp (stance-band ?listener trust) 0.0 1.0)) ?lr-tie))))

; (bonded-to-law ?listener) - @self takes ?listener to be acquainted with an officer of the law.
(define-func bonded-to-law (?listener)
  (bind @false ?bl-bonded)
  (for-each ?bl-bond (every {?listener (closeness-labels acquaintance-closeness) ?})
    (if (law-officer ?bl-bond.target)
        (then (bind @true ?bl-bonded) (break))))
  ?bl-bonded)

; (exposure-cost ?secret ?listener) - E: what it costs @self that ?listener knows ?secret, for the
; crime it is kept for - what the law brings on him, times the chance ?listener carries it there.
(define-func exposure-cost (?secret ?listener)
  (bind (crime-root ?secret) ?ec-crime)
  (cond
    (case (unsubstantial ?ec-crime) 0.0)
    (else (* (crime-penalty ?ec-crime) (law-reach ?listener)))))

; (shame-cost ?belief ?listener) - E for shame: for each man ?belief is kept from (concealed-from: the
; wife a lover is kept from), his care and esteem for him, times the chance ?listener tells him -
; certain when ?listener is he, likelier when @self holds ?listener knows him. Read off the label,
; whether or not any classifier has made the belief a secret. Only his own: another man's shame is not
; his to fear.
(define-func shame-cost (?belief ?listener)
  (bind 0.0 ?cost)
  (for-each ?kept (flip (eq ?belief.subject @self) (concealed-from ?belief) [])
    (bind (cond (case (eq ?kept ?listener) 1.0)
                (case (substantial (any {?listener (closeness-labels acquaintance-closeness) ?kept})) k-shame-passed-known)
                (else k-shame-passed-unknown))
          ?chance)
    (bind (/ (+ (clamp (stance-band ?kept care) 0.0 1.0) (clamp (stance-band ?kept esteem) 0.0 1.0)) 2.0) ?dear)
    (bind (+ ?cost (* k-shame-utility ?chance ?dear)) ?cost))
  ?cost)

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
      (bind (* (clamp (/ ?rl-days k-burden-full-days) 0.0 1.0) (/ (+ ?rl-volatility ?rl-withdrawal) 2.0)) ?rl-burden)
      (* k-relief-utility (clamp ?rl-felt 0.0 1.0) ?rl-burden (clamp (stance-band ?listener trust) 0.0 1.0)))))
