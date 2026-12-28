; ----------------------------------------------------------------------------
; secrets.mc - what a man keeps secret and what it costs or relieves him to tell it (Merlin
; docs/social/deception.md). A secret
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
; What being found unfaithful costs besides, whoever he is to them, as a share of that: a man is
; forgiven what ruins a woman.
(define-const k-unfaithful-woman-share 1.0)
(define-const k-unfaithful-man-share 0.4)
; How far the temper of the one a thing is kept from bends what his learning it costs, as a trait bends
; a feeling (trait-affect).
(define-const k-kept-temper-gain 0.8)
; What an unfaithful woman pays when a husband she holds dearest learns of it.
(define-const k-gravest-shame-utility 400.0)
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
; What a piece of news is worth to a listener tied to whom it is about, at the closest.
(define-const k-interest-utility 30.0)

; (crime-act ?act) - ?act, a belief, is an act the law punishes.
(define-func crime-act (?act)
  (and (is-belief ?act) (has-flag ?act.label reportable-crime)))

; (crimes-done) - every crime @self did, tried or is doing: a crime act of his not broken off. One he
; broke off before it concluded (interrupted), outbid or withdrawn, is no deed.
(define-func crimes-done ()
  (every <ever-crime @self ? (where (not (interrupted @o)))>:@o))

; (crime-root ?secret) - the crime ?secret, a belief @self keeps secret, is kept for; @nothing when it
; is kept for no crime.
(define-func crime-root (?secret)
  (bind ?cr-root @nothing)
  (for-each ?cr-each (secret ?secret)
    (if (crime-act ?cr-each)
        (then (bind ?cr-root ?cr-each) (break))))
  ?cr-root)

; (crime-kept ?belief) - ?belief is kept secret for a crime of his: the act, where he was then, the
; weapon, the bond and the debt that make the motive.
(define-func crime-kept (?belief)
  (substantial (crime-root ?belief)))

; The penalty a crime brings above which it is grave: never told anyone, however he trusts him. A
; lesser one is weighed like any secret.
(define-const k-grave-crime-penalty 500.0)

; (grave-crime-kept-in ?beliefs) - one of ?beliefs is kept for a grave crime: one whose penalty
; (crime-penalty) is above k-grave-crime-penalty.
(define-func grave-crime-kept-in (?beliefs)
  (bind ?kept @false)
  (for-each ?belief ?beliefs
    (bind ?crime (crime-root ?belief))
    (if (and (substantial ?crime) (> (crime-penalty ?crime) k-grave-crime-penalty)) (then (bind ?kept @true) (break))))
  ?kept)

; (crime-penalty ?crime) - what the law brings on @self for ?crime, done or only tried.
(define-func crime-penalty (?crime)
  (bind ?cp-penalty 0.0)
  (for-each-row crime-penalties /(crime ?cp-label) /(penalty ?cp-done) /(attempted ?cp-tried)
    (if (eq ?crime.label ?cp-label)
        (then (bind ?cp-penalty (flip (succeeded ?crime) ?cp-done ?cp-tried)) (break))))
  ?cp-penalty)

; (law-reach ?listener) - the chance ?listener carries what @self tells him to the law: certain for an
; officer of it, else what @self does not trust him in, times his tie to the law as @self takes it.
(define-func law-reach (?listener)
  (cond
    (case (matches ?listener <a-lawman>) 1.0)
    (else
      (bind ?lr-tie (flip (bonded-to-law ?listener) 1.0 k-law-reach-unbonded))
      (* (- 1.0 (clamp (stance-band ?listener trust) 0.0 1.0)) ?lr-tie))))

; (bonded-to-law ?listener) - @self takes ?listener to be acquainted with an officer of the law.
(define-func bonded-to-law (?listener)
  (bind ?bl-bonded (substantial (any {?listener relationship ?} (where (matches @o.target <a-lawman>)))))
  ?bl-bonded)

; (exposure-cost ?secret ?listener) - E: what it costs @self that ?listener knows ?secret, for the
; crime it is kept for - what the law brings on him, times the chance ?listener carries it there.
(define-func exposure-cost (?secret ?listener)
  (bind ?ec-crime (crime-root ?secret))
  (cond
    (case (unsubstantial ?ec-crime) 0.0)
    (else (crime-exposure ?ec-crime ?listener))))

; (crime-exposure ?crime ?listener) - what the law brings on @self for the crime ?crime, times the chance
; ?listener carries it there.
(define-func crime-exposure (?crime ?listener)
  (* (crime-penalty ?crime) (law-reach ?listener)))

; (shame-cost ?belief ?listener) - E for shame: for each man ?belief is kept from (concealed-from: the
; wife a lover is kept from), what his learning it costs (kept-cost), times the chance ?listener tells him -
; certain when ?listener is he, likelier when @self holds ?listener knows him. Read off the label,
; whether or not any classifier has made the belief a secret. Only his own: another man's shame is not
; his to fear.
(define-func shame-cost (?belief ?listener)
  (bind ?cost 0.0)
  (for-each ?kept (flip (eq ?belief.subject @self) (concealed-from ?belief) [])
    (bind ?chance (cond (case (eq ?kept ?listener) 1.0)
                        (case (substantial (any {?listener relationship ?kept})) k-shame-passed-known)
                        (else k-shame-passed-unknown)))
    (bind ?cost (+ ?cost (* ?chance (kept-cost ?belief ?kept)))))
  ?cost)

; (kept-cost ?belief ?kept) - what it costs @self that ?kept, whom his ?belief is kept from, learns it: as
; dear as he holds ?kept, and, unfaithful to him, his own name besides (unfaithful-share); more the more
; volatile he holds ?kept to be.
(define-func kept-cost (?belief ?kept)
  (any /most-substantial {?kept volatility ?volatility=0.5})
  (* k-shame-utility (+ (dearness ?kept) (unfaithful-share ?belief ?kept))
     (trait-felt 1.0 k-kept-temper-gain 0.0 0 ?volatility)))

; (unfaithful-share ?belief ?kept) - the name @self loses by ?belief, a lover or a liaison of his, before
; ?kept, whom he is to be faithful to: a woman more than a man; nothing for any other belief.
(define-func unfaithful-share (?belief ?kept)
  (any /most-substantial {@self gender ?gender=@nothing})
  (cond (case (not (and (matches ?belief <ever-intimate @self ?>)
                        (substantial (any {@self (faithful-tie-labels) ?kept}))))
          0.0)
        (case (eq ?gender female) k-unfaithful-woman-share)
        (else k-unfaithful-man-share)))

; (dearness ?person) - how dear @self holds ?person, from nothing to 1: his care and esteem for him.
(define-func dearness (?person)
  (/ (+ (clamp (stance-band ?person care) 0.0 1.0) (clamp (stance-band ?person esteem) 0.0 1.0)) 2.0))

; (indecorum-cost ?belief ?listener ?audience) - what telling ?belief, a matter improper to speak of
; (indecorous-telling), costs @self before ?listener, among those ?audience reaches: his decorum and
; politeness, for each way it is improper - ?listener of the other sex, of a class apart, or others
; hearing besides.
(define-func indecorum-cost (?belief ?listener ?audience)
  (bind ?cost 0.0)
  (if (has-flag ?belief indecorous-telling)
      (then
        (any /most-substantial {@self decorum ?decorum=0.5})
        (any /most-substantial {@self politeness ?politeness=0.5})
        (any /most-substantial {@self gender ?my-gender=@nothing})
        (any /most-substantial {?listener gender ?their-gender=@nothing})
        (any /most-substantial {@self class-situation ?my-class=@nothing})
        (any /most-substantial {?listener class-situation ?their-class=@nothing})
        (bind ?ways (+ (flip (and (substantial ?my-gender) (substantial ?their-gender) (neq ?my-gender ?their-gender)) 1.0 0.0)
                       (flip (and (substantial ?my-class) (substantial ?their-class) (neq ?my-class ?their-class)) 1.0 0.0)
                       (flip (> (count (hearers-of ?audience)) 1) 1.0 0.0)))
        (bind ?cost (* k-indecorum-utility (/ (+ ?decorum ?politeness) 2.0) ?ways))))
  ?cost)

; (ill-of-dead-cost ?belief) - what telling ?belief costs @self when it speaks ill of a man he holds
; dead: a stance against him (a negative signal verb), weighed by his decorum.
(define-func ill-of-dead-cost (?belief)
  (bind ?cost 0.0)
  (if (and (negative-stance ?belief.label) (is-object ?belief.target)
           (substantial (any <dead ?belief.target>)))
      (then
        (any /most-substantial {@self decorum ?decorum=0.5})
        (bind ?cost (* k-ill-of-dead-utility ?decorum))))
  ?cost)

; (telling-risk ?belief ?listener) - what telling ?listener ?belief, a risky thing of his own, costs
; @self: as he does not trust ?listener, weighed by his withdrawal. Another man's matters are not his
; to weigh so: nothing.
(define-func telling-risk (?belief ?listener)
  (bind ?cost 0.0)
  (if (and (eq ?belief.subject @self) (has-flag ?belief risky-telling))
      (then
        (any /most-substantial {@self withdrawal ?withdrawal=0.5})
        (bind ?cost (* k-risky-utility (- 1.0 (clamp (stance-band ?listener trust) 0.0 1.0)) ?withdrawal))))
  ?cost)

; (telling-earning ?belief ?listener) - what telling ?listener ?belief, a thing of his own, earns @self
; by what its label says telling it does (telling): a boast as he esteems him (narcissism,
; assertiveness), a share as he warms to him (enthusiasm), a trouble as he trusts him for help
; (withdrawal). Another man's matters earn him nothing so.
(define-func telling-earning (?belief ?listener)
  (bind ?earned 0.0)
  (if (eq ?belief.subject @self)
      (then
        (any /most-substantial {@self withdrawal ?withdrawal=0.5})
        (any /most-substantial {@self narcissism ?narcissism=0.5})
        (any /most-substantial {@self assertiveness ?assertiveness=0.5})
        (any /most-substantial {@self enthusiasm ?enthusiasm=0.5})
        (bind ?earned (+ (flip (has-flag ?belief boast-telling)
                               (* k-boast-utility (clamp (stance-band ?listener esteem) 0.0 1.0) (/ (+ ?narcissism ?assertiveness) 2.0)) 0.0)
                         (flip (has-flag ?belief share-telling)
                               (* k-share-utility (clamp (stance-band ?listener warmth) 0.0 1.0) ?enthusiasm) 0.0)
                         (flip (has-flag ?belief trouble-telling)
                               (* k-trouble-utility (clamp (stance-band ?listener trust) 0.0 1.0) ?withdrawal) 0.0)))))
  ?earned)

; (news-interest ?belief ?listener) - what ?belief is worth to ?listener as news: as he is tied to
; whom it is about, its subject or the man it is of, by the deepest bond @self holds him to hold toward
; either (bond-share): kin of the dead man care, a stranger to him does not.
(define-func news-interest (?belief ?listener)
  (bind ?tied 0.0)
  (for-each ?about [?belief.subject ?belief.target]
    (if (and (is-object ?about) (neq ?about ?listener))
        (then (bind ?tied (max ?tied (bond-share ?listener ?about))))))
  (* k-interest-utility ?tied))

; (bond-share ?holder ?person) - how close @self holds ?holder and ?person to be, from nothing (no
; bond) to 1 (intimate): one tie seen from either end - {?holder son ?person} or {?person mother
; ?holder} - the closer of the two readings (bond-share-from).
(define-func bond-share (?holder ?person)
  (max (bond-share-from ?holder ?person) (bond-share-from ?person ?holder)))

; (bond-share-from ?from ?to) - the closest of the ties @self holds ?from to hold toward ?to, from
; nothing to 1, any tie but a partner, a close one or a friend as the shallowest.
(define-func bond-share-from (?from ?to)
  (cond (case (substantial (any {?from (flag-labels intimate-partner) ?to})) 1.0)
        (case (substantial (any {?from (flag-labels close-to) ?to})) 0.75)
        (case (substantial (any {?from friend ?to})) 0.5)
        (case (substantial (any {?from relationship ?to})) 0.25)
        (else 0.0)))

; (told-worth ?beliefs ?listener) - what telling ?listener the beliefs ?beliefs earns @self: what
; telling each earns (telling-earning), what it is worth to him as news (news-interest), and the relief
; of telling it (relief).
(define-func told-worth (?beliefs ?listener)
  (bind ?worth 0.0)
  (for-each ?belief ?beliefs
    (bind ?worth (+ ?worth (telling-earning ?belief ?listener) (news-interest ?belief ?listener) (relief ?belief ?listener))))
  ?worth)

; (negative-stance ?label) - ?label is a stance against its target, a negative signal verb.
(define-func negative-stance (?label)
  (bind ?negative @false)
  (for-each-row signal-verbs /(neg0 ?neg0) /(neg1 ?neg1)
    (if (or (eq ?label ?neg0) (eq ?label ?neg1)) (then (bind ?negative @true) (break))))
  ?negative)

; (relief ?belief ?listener) - R: what telling ?listener ?belief relieves @self of - the burden he carries
; of it (burden-carried) as he trusts ?listener.
(define-func relief (?belief ?listener)
  (* (burden-carried ?belief) (clamp (stance-band ?listener trust) 0.0 1.0)))

; (burden-carried ?belief) - what carrying ?belief weighs on @self, all of it set down when it is told: its
; full weight (full-burden) by the days he has carried it (carried-share).
(define-func burden-carried (?belief)
  (bind ?crime (crime-root ?belief))
  (* (full-burden ?belief) (carried-share (flip (substantial ?crime) ?crime ?belief))))

; (carried-share ?carried) - how much of its full weight what @self has carried since ?carried began has
; come to, from nothing to 1 at k-burden-full-days.
(define-func carried-share (?carried)
  (clamp (/ (* /float 1.0 (elapsed /days (start-time ?carried))) k-burden-full-days) 0.0 1.0))

; (full-burden ?belief) - what carrying ?belief comes to weigh on @self:
; the strongest feeling he holds over the deed it is kept for - his guilt, his fear of its coming out -
; or, for a belief of his own no crime is behind, over the belief itself, at the level he carries it,
; as his nerves bear it.
(define-func full-burden (?belief)
  (bind ?crime (crime-root ?belief))
  (bind ?felt 0.0)
  (bind ?carried ?belief)
  (if (substantial ?crime) (then (bind ?carried ?crime)))
  (if (or (substantial ?crime) (eq ?belief.subject @self))
      (then
        (for-each ?feeling (every {@self emotion guilt|fear ?})
          (if (or (and (is-belief ?feeling.auxiliary) (eq ?feeling.auxiliary ?carried))
                  (has-cause ?feeling ?carried))
              (then (bind ?felt (max ?felt (emotion-strength ?feeling))))))))
  (cond
    (case (<= ?felt 0.0) 0.0)
    (else
      (any /most-substantial {@self volatility ?volatility=0.5})
      (any /most-substantial {@self withdrawal ?withdrawal=0.5})
      (* k-relief-utility (clamp ?felt 0.0 1.0) (/ (+ ?volatility ?withdrawal) 2.0)))))

