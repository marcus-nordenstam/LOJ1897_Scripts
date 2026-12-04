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
; hours (mood x trait scaling inside the mint ops). A feeling minted again for the same act is the
; same feeling, but a stance step is a new experience each time it is felt, so a row steps a stance
; only for an act newly learned (dirty-born): a band the step crosses re-appraises the act. What a wrong to another moves in
; a witness - the injustice and threat pressure on the wrongdoer, the anger at him - is
; scaled by how strongly he feels for the victim (felt-for): by the tie, by his care, a
; stranger only through compassion. Whether he does anything about it is decided apart,
; in the grievance outlets (funcs/grievance.mc). The categorize-threshold gate runs in
; the drain before any of these dispatch.
; ----------------------------------------------------------------------------

; Being cast off - a repudiation or a desertion - by one @self cares for: strong enough to move even a
; spouse's care (stiffness 0.2) by a third of the way to ill will.
(define-const k-forsaken-care-felt -5.0)

; Broken faith takes trust down hard, to mistrust at once from neutral, and care only a little: a
; betrayed wife still cares for the man who wronged her.
(define-const k-betrayed-trust-felt -3.0)

(define-const k-betrayed-care-felt -1.0)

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
    (mint-pressure [k injustice] ?actor (* /float 1440 (felt-for ?patient)))
    (if (bound-to ?patient)
        (then (mint-emotion [k anger] ?actor (* k-wronged-anger-hours (felt-for ?patient)))))))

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
    (mint-pressure [k existential-threat] ?actor (* /float 720 (felt-for ?patient)))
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

; -- betray-act (broken trust). Faith broken is felt on trust, hard, and on care a little; the anger
; cools warmth, and a friendship whose liking goes lapses with it (thinks/classify/classify-friend.mc).
(reflex {?actor betray-act @self ?betray-act}
  (lint-waive reflex-duplicate-pattern)
  (effects
    (mint-emotion [k anger] ?actor 24)
    (mint-emotion [k grief] ?actor 168)
    (mint-pressure [k attachment-loss] ?actor 2160)))

(reflex {?actor betray-act @self ?betray-act}
  (when (dirty-born))
  (effects
    (feel-stance ?actor trust k-betrayed-trust-felt ?betray-act)
    (feel-stance ?actor care k-betrayed-care-felt ?betray-act)))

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
  (lint-waive reflex-duplicate-pattern)
  (effects
    (mint-emotion [k shame] ?repudiation-act 2160)
    (mint-emotion [k grief] ?actor 720)
    (mint-pressure [k status-loss] @nothing 4320)
    (mint-pressure [k attachment-loss] ?actor 1440)))

(reflex {?actor repudiation-act @self ?repudiation-act}
  (when (dirty-born))
  (effects (feel-stance ?actor care k-forsaken-care-felt ?repudiation-act)))

(reflex {?actor repudiation-act ?patient ?repudiation-act}
  (effects
    (mint-emotion [k contempt] ?patient 96)))

; -- abandonment-act (disinheritance / desertion) --
(reflex {?actor abandonment-act @self ?abandonment-act}
  (lint-waive reflex-duplicate-pattern)
  (effects
    (mint-emotion [k grief] ?actor 720)
    (mint-emotion [k distress] ?abandonment-act 168)
    (mint-pressure [k attachment-loss] ?actor 2160)
    (mint-pressure [k status-loss] @nothing 1440)))

(reflex {?actor abandonment-act @self ?abandonment-act}
  (when (dirty-born))
  (effects (feel-stance ?actor care k-forsaken-care-felt ?abandonment-act)))

(reflex {@self abandonment-act ?patient ?abandonment-act}
  (effects
    (mint-emotion [k guilt] ?abandonment-act 720)
    (mint-pressure [k moral-violation] @self 1440)))

(reflex {?actor abandonment-act ?patient ?abandonment-act}
  (effects
    (mint-emotion [k distress] ?abandonment-act 48)
    ; 60 days; shorter decayed before the monthly deliberate could see it.
    (mint-pressure [k injustice] ?actor (* /float 1440 (felt-for ?patient)))
    (if (bound-to ?patient)
        (then (mint-emotion [k anger] ?actor (* k-wronged-anger-hours (felt-for ?patient)))))))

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
; of @self's stance toward him, and one about the man who brought it on him; the band of care that is
; attachment, love.
(define-const k-grief-hours 720.0)

(define-const k-misfortune-feeling-hours 24.0)

(define-const k-deep-care-band 2.0)

; How long @self is sorry for a friend who told him of a misfortune, when he holds the friend to love
; the one it befell, or only to cherish him.
(define-const k-friend-deep-loss-hours 24.0)

(define-const k-friend-loss-hours 12.0)

; (feel-for-misfortune ?victim ?misfortune ?actor) - what @self feels about the misfortune ?misfortune
; (a belief: an illness, a death, a harm, a loss) befalling ?victim, however he came to know it, and
; about ?actor, who brought it about (@nothing when nobody did) - by his own affect toward ?victim
; alone, never by a tie: a man who wishes his daughter ill does not grieve her, a woman who still loves
; the husband who put her away does. For ?victim: grief, when it is his death and @self loved him
; (care at k-deep-care-band) - the loss of an attachment, which liking alone is not; else sympathy for
; one he cares for or likes; joy for one he wishes ill, contempt for one he despises, relief for one he
; fears - several at once. A harm to a
; man he already holds dead is felt through his death, so ?victim is felt for once. A victim he bears
; no feeling moves him only through the friend who told him (friend-loss). What he feels for ?victim
; moves him toward ?actor (feel-toward-actor).
(define-func feel-for-misfortune (?victim ?misfortune ?actor)
  (bind (stance-band ?victim care) ?care)
  (bind (stance-band ?victim warmth) ?warmth)
  (bind (stance-band ?victim esteem) ?esteem)
  (bind (stance-band ?victim dread) ?dread)
  (bind (> ?dread 0.0) ?feared)
  (bind (and (< ?esteem 0.0) (<= ?care 0.0)) ?despised)
  (bind (and (>= ?care 0.0) (or (> ?care 0.0) (> ?warmth 0.0))) ?fond)
  (bind (and ?fond (>= ?care k-deep-care-band)) ?deep)
  (bind (and (is-kind ?misfortune.target) (is-a ?misfortune.target [k dead])) ?death)
  (bind (and ?death ?deep) ?grieves)
  (bind (flip ?grieves k-grief-hours (* k-misfortune-feeling-hours (max ?care ?warmth))) ?fond-hours)
  (if (or ?death (unsubstantial (any {?victim condition [k dead]})))
      (then
        (cond
          (case ?grieves (mint-emotion [k grief] ?victim ?fond-hours))
          (case ?fond (mint-emotion [k sympathy] ?victim ?fond-hours))
          (case (< ?care 0.0) (mint-emotion [k joy] ?victim (* k-misfortune-feeling-hours (- 0.0 ?care)))))
        (if ?despised
            (then (mint-emotion [k contempt] ?victim (* k-misfortune-feeling-hours (- 0.0 ?esteem)))))
        (if ?feared
            (then (mint-emotion [k relief] ?victim (* k-misfortune-feeling-hours ?dread))))
        (if (not (or ?fond ?despised ?feared (neq ?care 0.0)))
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

; (friend-loss ?victim ?misfortune) - @self, who bears ?victim no feeling, was told of the misfortune by
; one he cares for or likes, whom he holds to have cared for ?victim: he is sorry for the friend, the
; longer if he holds that he loved him, as a courtesy to him. Told by anyone else, or by one he holds
; to have felt nothing for ?victim, he feels nothing.
(define-func friend-loss (?victim ?misfortune)
  (bind (what-teller ?misfortune) ?teller)
  (if (and (is-object ?teller)
           (neq ?teller ?victim)
           (or (> (stance-band ?teller care) 0.0) (> (stance-band ?teller warmth) 0.0)))
      (then
        (cond
          (case (substantial (any {?teller love ?victim}))
            (mint-emotion [k sympathy] ?teller k-friend-deep-loss-hours))
          (case (substantial (any {?teller cherish ?victim}))
            (mint-emotion [k sympathy] ?teller k-friend-loss-hours))))))

; How strongly @self feels a wrong done to ?patient, 0..1: at full for his kin - a wrong to his blood,
; whatever else he feels for him - and for one he loves; at part for one he cherishes; a stranger, or
; one he only knows, only through his compassion, a little; nothing for one he wishes ill.
(define-const k-kin-felt-for 1.0)

(define-const k-love-felt-for 1.0)

(define-const k-cherish-felt-for 0.6)

(define-const k-stranger-felt-for 0.4)

; How long a kinsman, or one who cares for the victim, is angry at the man who wronged him, at full
; feeling.
(define-const k-wronged-anger-hours 72.0)

; (felt-for ?patient) - how strongly @self feels a wrong done to ?patient; 1 when ?patient is no one.
(define-func felt-for (?patient)
  (bind (stance-band ?patient care) ?care)
  (any {@self compassion ?compassion=0.5})
  (cond
    (case (not (is-object ?patient)) 1.0)
    (case (kin-to ?patient) k-kin-felt-for)
    (case (>= ?care k-deep-care-band) k-love-felt-for)
    (case (> ?care 0.0) k-cherish-felt-for)
    (case (< ?care 0.0) 0.0)
    (else (* k-stranger-felt-for ?compassion))))

; (bound-to ?patient) - ?patient is @self's kin, or one he cares for.
(define-func bound-to (?patient)
  (and (is-object ?patient) (or (kin-to ?patient) (> (stance-band ?patient care) 0.0))))

; (kin-to ?person) - @self holds ?person of his blood.
(define-func kin-to (?person)
  (substantial (any {@self (labels-under [k kin-group]) ?person})))
