; ----------------------------------------------------------------------------
; reactions (reflex, react phase) - the category reaction doctrine.
;
; A construal is the transient clause {actor <category> patient <act>} construe made
; (construe-acts.mc, construe-speech.mc); its aux is the act construed.
; POV is WHERE @self SITS in the gate:
;   {?actor CAT @self ?act}    - patient row (it was done to me)
;   {@self CAT ?patient ?act}  - actor row (I did it)
;   {?actor CAT ?patient ?act} - third-party row (a free var never binds @self on a
;                                react gate, so the three are disjoint)
; Mints ride the construed act as /caused_by; salience is the authored base in
; hours (mood x trait scaling inside the mint ops). Third-party PRESSURE
; salience additionally scales by (mobilisation-scale <patient>) - kin x warmth
; x justice; emotions are never scaled (feeling for a stranger is cheap,
; taking up arms for one is not). The categorize-threshold gate runs in the
; drain before any of these dispatch.
; ----------------------------------------------------------------------------

; A betrayal, a repudiation or a desertion by one @self cares for: strong enough to move even a
; spouse's care (stiffness 0.2) by a third of the way to hate.
(define-const k-forsaken-care-felt -5.0)

; -- wrong-act (umbrella: any wronging - accumulates with the specific rows) --
(reflex {?actor wrong-act @self ?wrong-act}
  (effects
    (mint-emotion [k anger] ?actor 24)
    (mint-emotion [k distress] ?wrong-act 72)
    (mint-pressure [k humiliation] ?actor 720)
    (mint-pressure [k injustice] ?actor 2160)))

(reflex {@self wrong-act ?patient ?wrong-act}
  (effects
    (mint-emotion [k guilt] ?wrong-act 720)
    (mint-emotion [k fear] ?wrong-act 168)
    (mint-pressure [k moral-violation] @self 2160)
    (mint-pressure [k exposure-risk] ?patient 1440)))

(reflex {?actor wrong-act ?patient ?wrong-act}
  (effects
    (mint-emotion [k distress] ?wrong-act 24)
    (mint-emotion [k fear] ?actor 48)
    ; 60 days: survives 2 monthly deliberate cycles so a witness keeps their
    ; grievance long enough to act on it.
    (mint-pressure [k injustice] ?actor (* /float 1440 (mobilisation-scale ?patient)))))

; -- harm-act (physical / mortal injury) --
(reflex {?actor harm-act @self ?harm-act}
  (effects
    (mint-emotion [k fear] ?actor 168)
    (mint-pressure [k existential-threat] ?actor 2160)))

(reflex {@self harm-act ?patient ?harm-act}
  (effects
    (mint-emotion [k fear] ?harm-act 168)))

(reflex {?actor harm-act ?patient ?harm-act}
  (effects
    (mint-emotion [k fear] ?actor 48)
    (mint-pressure [k existential-threat] ?actor (* /float 720 (mobilisation-scale ?patient)))
    (feel-for-misfortune ?patient ?harm-act ?actor)))

; -- misfortune-act (something bad befalling a man with no actor - his health failing, his death).
; The agent slot is what befell him.
(reflex {?befallen misfortune-act ?victim ?misfortune-act}
  (effects (feel-for-misfortune ?victim ?misfortune-act @nothing)))

; -- appropriation-act (theft / fraud / embezzlement) --
(reflex {?actor appropriation-act @self ?appropriation-act}
  (effects
    (mint-emotion [k anger] ?actor 168)
    (mint-pressure [k resource-scarcity] @nothing 1440)))

(reflex {@self appropriation-act ?patient ?appropriation-act}
  (effects
    (mint-pressure [k exposure-risk] ?patient 1440)))

(reflex {?actor appropriation-act ?patient ?appropriation-act}
  (effects
    (mint-emotion [k distress] ?appropriation-act 24)))

; -- suffer-loss-act (patient lost something - a theft, ruin). The agent slot is the one who
; took it, often unknown, so the pressure drives acquisitive deliberation, not aggression. No actor row. A bystander feels for a patient he
; knows as a person; the thief's own @unknown victim is no one to feel for.
(reflex {?taker suffer-loss-act @self ?suffer-loss-act}
  (effects
    (mint-emotion [k anger] ?taker 72)
    (mint-emotion [k distress] ?suffer-loss-act 168)
    (mint-pressure [k resource-scarcity] @nothing 1440)))

(reflex {?taker suffer-loss-act ?patient ?suffer-loss-act}
  (when (is-a ?patient [k human]))
  (effects (feel-for-misfortune ?patient ?suffer-loss-act ?taker)))

; -- coercion-act (forcible compulsion) --
(reflex {?actor coercion-act @self ?coercion-act}
  (effects
    (mint-emotion [k fear] ?actor 168)
    (mint-pressure [k autonomy-loss] ?actor 1440)
    (mint-pressure [k existential-threat] ?actor 720)))

(reflex {@self coercion-act ?patient ?coercion-act}
  (effects
    (mint-pressure [k moral-violation] @self 720)))

(reflex {?actor coercion-act ?patient ?coercion-act}
  (effects
    (mint-emotion [k fear] ?actor 48)))

; -- threaten-act (menace / extortion / implicit harm) --
(reflex {?actor threaten-act @self ?threaten-act}
  (effects
    (mint-emotion [k fear] ?actor 72)
    (mint-pressure [k existential-threat] ?actor 720)))

(reflex {?actor threaten-act ?patient ?threaten-act}
  (effects
    (mint-emotion [k fear] ?actor 24)))

; -- slight-act (insult / mock / lesser affront). 2-week humiliation base: a
; SINGLE insult fades before the monthly deliberate sees it, but re-mints ADD
; salience, so repeated insult builds past the action threshold (slow-burn
; grudge, not instant brooding).
(reflex {?actor slight-act @self ?slight-act}
  (effects
    (mint-emotion [k anger] ?actor 8)
    (mint-emotion [k contempt] ?actor 48)
    (mint-pressure [k humiliation] ?actor 336)))

(reflex {@self slight-act ?patient ?slight-act}
  (effects
    (mint-emotion [k pride] @self 24)))

(reflex {?actor slight-act ?patient ?slight-act}
  (effects
    (mint-emotion [k contempt] ?actor 24)
    (witness-aversion ?actor [k slight-act] ?slight-act)))

; -- rivalrous-act (actor positionally outcompetes patient): the loser feels
; the loss; the winner takes the prize, not the emotional payoff. 6-month
; rivalry base: slower than humiliation, faster than injustice.
(reflex {?actor rivalrous-act @self ?rivalrous-act}
  (effects
    (mint-emotion [k envy] ?actor 168)
    (mint-emotion [k contempt] ?actor 48)
    (mint-pressure [k rivalry-pressure] ?actor 4320)))

(reflex {?actor rivalrous-act ?patient ?rivalrous-act}
  (effects
    (mint-emotion [k envy] ?actor 24)))

; -- betray-act (broken trust). Betrayal sours care; the remembered wrong ends the friendship
; (thinks/classify/classify-friend.mc), and the trust collapse rides the emotion->stance coupling.
(reflex {?actor betray-act @self ?betray-act}
  (effects
    (mint-emotion [k anger] ?actor 24)
    (mint-emotion [k grief] ?actor 168)
    (mint-pressure [k attachment-loss] ?actor 2160)
    (feel-stance ?actor care k-forsaken-care-felt ?betray-act)))

; The affair supplement: a betrayal whose construed act is a LOVER belief also
; mints contempt at the interloper (the affair's other party) and the
; humiliation the non-lethal recourse rules (affair-fallout) gate on.
; Subsumes the retired appraise-betrayal C++ primitive.
(reflex {?partner betray-act @self {?partner lover ?interloper}}
  (effects
    (mint-emotion [k contempt] ?interloper 120)
    (mint-pressure [k humiliation] ?partner 720)))

(reflex {@self betray-act ?patient ?betray-act}
  (effects
    (mint-emotion [k guilt] ?betray-act 720)
    (mint-pressure [k moral-violation] @self 1440)
    (mint-pressure [k exposure-risk] ?patient 1440)))

; A witness feels contempt for the betrayer; the sadist's trait_affect rows turn it into
; schadenfreude, joy and pride from nothing where the contempt goes.
(reflex {?actor betray-act ?patient ?betray-act}
  (effects
    (mint-construed-emotion betray-act [k contempt] ?actor 48)
    (mint-construed-emotion betray-act [k joy] ?betray-act 0)
    (mint-construed-emotion betray-act [k pride] @self 0)))

; -- degrade-act (a deliberated PUBLIC put-down): the audience makes the
; injury a STATUS event - shame + status-loss plus anger at the mocker.
(reflex {?actor degrade-act @self ?degrade-act}
  (effects
    (mint-emotion [k shame] ?degrade-act 720)
    (mint-emotion [k anger] ?actor 168)
    (mint-pressure [k humiliation] ?actor 1440)
    (mint-pressure [k status-loss] @nothing 1440)))

(reflex {@self degrade-act ?patient ?degrade-act}
  (effects
    (mint-emotion [k pride] @self 24)))

(reflex {?actor degrade-act ?patient ?degrade-act}
  (effects
    (mint-emotion [k contempt] ?actor 24)))

; -- expose-act (public disclosure of a band-4+ secret) --
(reflex {?actor expose-act @self ?expose-act}
  (effects
    (mint-emotion [k shame] ?expose-act 720)
    (mint-pressure [k humiliation] ?actor 1440)
    (mint-pressure [k status-loss] @nothing 2160)))

(reflex {@self expose-act ?patient ?expose-act}
  (effects
    (mint-pressure [k exposure-risk] ?patient 720)))

; -- repudiation-act (a husband divorces an adulterous wife): the disgrace
; lands on the PATIENT; third parties side with the wronged husband, so their
; contempt targets HER.
(reflex {?actor repudiation-act @self ?repudiation-act}
  (effects
    (mint-emotion [k shame] ?repudiation-act 2160)
    (mint-emotion [k grief] ?actor 720)
    (mint-pressure [k status-loss] @nothing 4320)
    (mint-pressure [k attachment-loss] ?actor 1440)
    (feel-stance ?actor care k-forsaken-care-felt ?repudiation-act)))

(reflex {?actor repudiation-act ?patient ?repudiation-act}
  (effects
    (mint-emotion [k contempt] ?patient 96)))

; -- abandonment-act (disinheritance / desertion) --
(reflex {?actor abandonment-act @self ?abandonment-act}
  (effects
    (mint-emotion [k grief] ?actor 720)
    (mint-emotion [k distress] ?abandonment-act 168)
    (mint-pressure [k attachment-loss] ?actor 2160)
    (mint-pressure [k status-loss] @nothing 1440)
    (feel-stance ?actor care k-forsaken-care-felt ?abandonment-act)))

(reflex {@self abandonment-act ?patient ?abandonment-act}
  (effects
    (mint-emotion [k guilt] ?abandonment-act 720)
    (mint-pressure [k moral-violation] @self 1440)))

(reflex {?actor abandonment-act ?patient ?abandonment-act}
  (effects
    (mint-emotion [k distress] ?abandonment-act 48)
    ; 60 days; shorter decayed before the monthly deliberate could see it.
    (mint-pressure [k injustice] ?actor (* /float 1440 (mobilisation-scale ?patient)))))

; -- aid-act / provision-act / help-act (direct assistance / giving). A single
; favour is a WARMTH nudge, not an instant friendship: gratitude couples to
; warmth, and repeated kindnesses accumulate into a like band
; (thinks/classify/classify-friend.mc).
(reflex {?actor help-act @self ?help-act}
  (effects
    (mint-emotion [k gratitude] ?actor 168)
    (mint-emotion [k relief] ?help-act 72)))

(reflex {@self help-act ?patient ?help-act}
  (effects
    (mint-emotion [k pride] @self 72)))

(reflex {?actor help-act ?patient ?help-act}
  (effects
    (mint-emotion [k affection] ?actor 48)))

(reflex {?actor aid-act @self ?aid-act}
  (effects
    (mint-emotion [k gratitude] ?actor 168)))

(reflex {?actor provision-act @self ?provision-act}
  (effects
    (mint-emotion [k gratitude] ?actor 168)))

; -- honour-act / commitment-act. Honour mints admiration toward the actor;
; the stance coupling routes it to esteem (the retired `respects` attitude).
(reflex {?actor honour-act @self ?honour-act}
  (effects
    (mint-emotion [k pride] @self 168)
    (mint-emotion [k gratitude] ?actor 168)
    (mint-emotion [k admiration] ?actor 168)))

(reflex {@self honour-act ?patient ?honour-act}
  (effects
    (mint-emotion [k pride] @self 72)))

(reflex {?actor honour-act ?patient ?honour-act}
  (effects
    (mint-emotion [k affection] ?actor 48)))

(reflex {?actor commitment-act @self ?commitment-act}
  (effects
    (mint-emotion [k gratitude] ?actor 168)))

; An emotion over the act a reflex construes as ?category, which the trait_affect rows of that
; category bend.
(define-func mint-construed-emotion (?category ?kind ?focus ?hours)
  (mint-emotion-felt ?kind ?focus (feeling-salience ?kind ?hours ?category) @nothing))

(define-func mint-pressure (?kind ?focus ?hours)
  (end-where ?orphan {@self pressure ? ?} (not (has-live-cause ?orphan)))
  (bind (feeling-salience ?kind ?hours @nothing) ?salience)
  (if (>= ?salience 1.0)
      (then (mint-feeling pressure ?kind ?focus ?salience k-max-pressure-salience @false @nothing))))

; How long grief for one lost is felt; how long a feeling about another's misfortune is felt per band
; of @self's stance toward him, and one about the man who brought it on him; the care band that is
; loving him deeply.
(define-const k-grief-hours 720.0)

(define-const k-misfortune-feeling-hours 24.0)

(define-const k-deep-care-band 2.0)

; How long @self is sorry for a friend who told him of a misfortune, when he holds the friend close to
; the one it befell, or only fond of him.
(define-const k-friend-close-loss-hours 24.0)

(define-const k-friend-loss-hours 12.0)

; (close-tie ?a ?b) - @self holds ?a and ?b close: a bond under close-ties either way between them, or
; both of one family (funcs/family.mc), a couple and their children.
(define-func close-tie (?a ?b)
  (or (substantial (any {?a (labels-named-under [k close-ties]) ?b /ever}))
      (substantial (any {?b (labels-named-under [k close-ties]) ?a /ever}))
      (share-family ?a ?b)))

; (share-family ?a ?b) - @self holds ?a and ?b members of one family, now or before a death ended it.
(define-func share-family (?a ?b)
  (bind @false ?shared)
  (for-each ?membership (every {? member ?a /ever})
    (if (substantial (any {?membership.subject member ?b /ever}))
        (then (bind @true ?shared) (break))))
  ?shared)

; (feel-for-misfortune ?victim ?misfortune ?actor) - what @self feels about the misfortune ?misfortune
; (a belief: an illness, a death, a harm, a loss) befalling ?victim, however he came to know it, and
; about ?actor, who brought it about (@nothing when nobody did), as he himself stands toward ?victim.
; For ?victim: grief, when it is his death and @self loved him deeply or was close to him bearing him
; no ill (wishing him none, neither despising nor fearing him); else sympathy for one he holds dear
; (cares for, or is close to bearing no ill); joy for one he wishes ill, contempt for one he despises,
; relief for one he fears - several at once. A harm to a man he already holds dead is felt through his
; death, so ?victim is felt for once. A victim he has no stance toward moves him only through the friend
; who told him (friend-loss). What he feels for ?victim moves him toward ?actor (feel-toward-actor).
(define-func feel-for-misfortune (?victim ?misfortune ?actor)
  (bind (stance-band ?victim care) ?care)
  (bind (stance-band ?victim esteem) ?esteem)
  (bind (stance-band ?victim dread) ?dread)
  (bind (> ?dread 0.0) ?feared)
  (bind (and (< ?esteem 0.0) (<= ?care 0.0)) ?despised)
  (bind (and (>= ?care 0.0) (not ?despised) (not ?feared) (close-tie @self ?victim)) ?close)
  (bind (or (> ?care 0.0) ?close) ?dear)
  (bind (and (is-kind ?misfortune.target) (is-a ?misfortune.target [k dead])) ?death)
  (bind (and ?death (or (>= ?care k-deep-care-band) ?close)) ?grieves)
  (bind (flip ?grieves k-grief-hours (* k-misfortune-feeling-hours (max ?care 1.0))) ?dear-hours)
  (if (or ?death (unsubstantial (any {?victim condition [k dead]})))
      (then
        (cond
          (case ?grieves (mint-emotion [k grief] ?victim ?dear-hours))
          (case ?dear (mint-emotion [k sympathy] ?victim ?dear-hours))
          (case (< ?care 0.0) (mint-emotion [k joy] ?victim (* k-misfortune-feeling-hours (- 0.0 ?care)))))
        (if ?despised
            (then (mint-emotion [k contempt] ?victim (* k-misfortune-feeling-hours (- 0.0 ?esteem)))))
        (if ?feared
            (then (mint-emotion [k relief] ?victim (* k-misfortune-feeling-hours ?dread))))
        (if (not (or ?dear ?despised ?feared (neq ?care 0.0)))
            (then (friend-loss ?victim ?misfortune)))))
  (if (is-object ?actor)
      (then (feel-toward-actor ?victim ?actor))))

; (feel-toward-actor ?victim ?actor) - what @self feels for ?victim, whatever it was felt over, moves him
; toward ?actor, who brought a misfortune on him: anger at the man who harmed one he grieves or is sorry
; for, gratitude to the man who harmed one whose misfortune gladdened or relieved him.
(define-func feel-toward-actor (?victim ?actor)
  (cond
    (case (substantial (any {@self emotion [k grief] ?victim})) (mint-emotion [k anger] ?actor k-grief-hours))
    (case (substantial (any {@self emotion [k sympathy] ?victim}))
      (mint-emotion [k anger] ?actor k-misfortune-feeling-hours))
    (case (substantial (any {@self emotion [k joy|relief] ?victim}))
      (mint-emotion [k gratitude] ?actor k-misfortune-feeling-hours))))

; (friend-loss ?victim ?misfortune) - @self, a stranger to ?victim, was told of the misfortune by a
; friend - one he cares for or holds a friend - whom he holds close to ?victim: he is sorry for the
; friend, the longer the closer he holds the two, as a courtesy to him. Told by anyone else, or by a
; friend he does not hold close to ?victim, he feels nothing.
(define-func friend-loss (?victim ?misfortune)
  (bind (what-teller ?misfortune) ?teller)
  (if (and (is-object ?teller)
           (neq ?teller ?victim)
           (or (> (stance-band ?teller care) 0.0)
               (substantial (any {@self (labels-named-under [k friend-ties]) ?teller}))))
      (then
        (cond
          (case (close-tie ?teller ?victim) (mint-emotion [k sympathy] ?teller k-friend-close-loss-hours))
          (case (substantial (any {?teller like|adore|cherish|love ?victim}))
            (mint-emotion [k sympathy] ?teller k-friend-loss-hours))))))

(define-func mobilisation-scale (?patient)
  (bind (cond
          (case {@self adore ?patient /ever} 1.0)
          (case {@self like ?patient /ever} 0.70)
          (case {@self dislike ?patient /ever} 0.12)
          (case {@self detest ?patient /ever} 0.05)
          (else 0.30)) ?warmth)
  (bind (flip {@self (labels-named-under [k close-ties]) ?patient /ever} 2.0 1.0) ?closeness)
  (any {@self compassion ?compassion=0.5})
  (bind (+ 0.35 (* (- 1.0 0.35) ?compassion)) ?justice)
  (flip (is-object ?patient)
        (clamp (* (* ?justice ?warmth) ?closeness) 0.0 1.25)
        1.0))
