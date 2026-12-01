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
; What saying an improper thing costs a man of every decorum, for each way it is improper (the other
; sex, a class apart, company); and speaking ill of the dead.
(define-const k-indecorum-utility 40.0)
(define-const k-ill-of-dead-utility 60.0)
; What telling a thing of his own does, at its most (Merlin docs/plans/relationship_plan.md, "What
; telling a label does"): a risky one could get back to him; a boast earns the listener's good opinion,
; a share brings them closer, a trouble may bring help.
(define-const k-risky-utility 60.0)
(define-const k-boast-utility 30.0)
(define-const k-share-utility 30.0)
(define-const k-trouble-utility 40.0)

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

; (crime-kept ?belief) - ?belief is kept secret for a crime of his: the act, where he was then, the
; weapon, the bond and the debt that make the motive.
(define-func crime-kept (?belief)
  (substantial (crime-root ?belief)))

; (crime-kept-in ?beliefs) - one of ?beliefs is kept for a crime (crime-kept).
(define-func crime-kept-in (?beliefs)
  (bind @false ?kept)
  (for-each ?belief ?beliefs
    (if (crime-kept ?belief) (then (bind @true ?kept) (break))))
  ?kept)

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

; (indecorum-cost ?belief ?listener ?audience) - what telling ?belief, a matter improper to speak of
; (indecorous-telling), costs @self before ?listener, among those ?audience reaches: his decorum and
; politeness, for each way it is improper - ?listener of the other sex, of a class apart, or others
; hearing besides.
(define-func indecorum-cost (?belief ?listener ?audience)
  (bind 0.0 ?cost)
  (if (telling ?belief [k indecorous-telling])
      (then
        (any {@self decorum ?decorum=0.5})
        (any {@self politeness ?politeness=0.5})
        (any {@self gender ?my-gender=@nothing})
        (any {?listener gender ?their-gender=@nothing})
        (any {@self class-situation ?my-class=@nothing})
        (any {?listener class-situation ?their-class=@nothing})
        (bind (+ (flip (and (substantial ?my-gender) (substantial ?their-gender) (neq ?my-gender ?their-gender)) 1.0 0.0)
                 (flip (and (substantial ?my-class) (substantial ?their-class) (neq ?my-class ?their-class)) 1.0 0.0)
                 (flip (> (count (hearers-of ?audience)) 1) 1.0 0.0))
              ?ways)
        (bind (* k-indecorum-utility (/ (+ ?decorum ?politeness) 2.0) ?ways) ?cost)))
  ?cost)

; (ill-of-dead-cost ?belief) - what telling ?belief costs @self when it speaks ill of a man he holds
; dead: a stance against him (a negative signal verb), weighed by his decorum.
(define-func ill-of-dead-cost (?belief)
  (bind 0.0 ?cost)
  (if (and (negative-stance ?belief.label) (is-object ?belief.target)
           (substantial (any {?belief.target condition [k dead]})))
      (then
        (any {@self decorum ?decorum=0.5})
        (bind (* k-ill-of-dead-utility ?decorum) ?cost)))
  ?cost)

; (telling-cost ?belief ?listener) - what telling ?listener ?belief, a thing of his own, does to @self
; by what its label says telling it does (telling): a risky one costs as he does not trust ?listener
; (withdrawal); a boast earns as he esteems him (narcissism, assertiveness), a share as he warms to him
; (enthusiasm), a trouble as he trusts him for help (withdrawal) - earned, so less than nothing. Another
; man's matters are not his to weigh so: nothing.
(define-func telling-cost (?belief ?listener)
  (bind 0.0 ?cost)
  (if (eq ?belief.subject @self)
      (then
        (any {@self withdrawal ?withdrawal=0.5})
        (any {@self narcissism ?narcissism=0.5})
        (any {@self assertiveness ?assertiveness=0.5})
        (any {@self enthusiasm ?enthusiasm=0.5})
        (bind (clamp (stance-band ?listener trust) 0.0 1.0) ?trust)
        (bind (+ (flip (telling ?belief [k risky-telling]) (* k-risky-utility (- 1.0 ?trust) ?withdrawal) 0.0)
                 (flip (telling ?belief [k boast-telling])
                       (- 0.0 (* k-boast-utility (clamp (stance-band ?listener esteem) 0.0 1.0) (/ (+ ?narcissism ?assertiveness) 2.0))) 0.0)
                 (flip (telling ?belief [k share-telling])
                       (- 0.0 (* k-share-utility (clamp (stance-band ?listener warmth) 0.0 1.0) ?enthusiasm)) 0.0)
                 (flip (telling ?belief [k trouble-telling]) (- 0.0 (* k-trouble-utility ?trust ?withdrawal)) 0.0))
              ?cost)))
  ?cost)

; (negative-stance ?label) - ?label is a stance against its target, a negative signal verb.
(define-func negative-stance (?label)
  (bind @false ?negative)
  (for-each-row signal_verbs [/neg0 ?neg0] [/neg1 ?neg1]
    (if (or (eq ?label ?neg0) (eq ?label ?neg1)) (then (bind @true ?negative) (break))))
  ?negative)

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
