; ----------------------------------------------------------------------------
; reactions (reflex, react phase) - what a construed act makes @self feel.
;
; A construal is the transient clause {actor <category> patient <act>} construe made
; (construe-acts-reflex.mc, construe-speech-reflex.mc, an act's (construed-act ..)); its aux is the act construed.
; POV is WHERE @self SITS in the gate:
;   {?actor CAT @self ?act}    - patient row (it was done to me)
;   {@self CAT ?patient ?act}  - actor row (I did it)
;   {?actor CAT ?patient ?act} - witness row (a free var never binds @self on a react gate, so the
;                                three are disjoint)
; Every reflex here dispatches into one table, `reactions`, walked by (react ..): each row a feeling
; the construal brings - its kind, its focus (the actor, the patient, the act, or @self), the
; weight of the event, its course and span, and what scales it. The feeling rides the construed act
; as /caused_by. A feeling minted again for the same act is the same feeling, but a stance step is a
; new experience each time it is felt, so a row that steps a stance reacts only to an act newly
; learned (dirty-born). What a wrong to another moves in a witness is scaled by how strongly he
; feels for the victim (felt-for): by the tie, by his care, a stranger only through compassion.
; Whether he does anything about it is decided apart, in the grievance outlets (funcs/grievance.mc).
; ----------------------------------------------------------------------------

; Being cast off - a repudiation or a desertion - by one @self cares for: strong enough to move even a
; spouse's care (stiffness 0.2) by a third of the way to ill will.
(define-const k-forsaken-care-felt -5.0)

; Broken faith takes trust down hard, to mistrust at once from neutral, and care only a little: a
; betrayed wife still cares for the man who wronged her.
(define-const k-betrayed-trust-felt -3.0)

(define-const k-betrayed-care-felt -1.0)

; What each construed act makes each party feel. pov: patient (done to @self), actor (done by
; @self), witness. focus: actor, patient, act or self. weight: the strength of the event, 0..1.
; course: held (kept while its situation is open, moved by what happens) or passing (an episode).
; span: hours a passing feeling fades over, or a held one habituates over, 0 for a held one that
; never does. by: felt-for (a witness feels as strongly as he feels for the victim), gravity
; (weight and span grow with the wrong's severity: a graver grievance is stronger and slower to
; fade), grave-holds (weight grows with the severity; a wrong of ordinary severity or worse never
; habituates), crime (only over a crime whose patient lives to tell of it, could-tell), or _.
;   A wrong done to @self leaves a grievance (anger held at the wrongdoer), and degradation at his
; hands (humiliation, which drives revenge where shame drives withdrawal). A wrong of his own leaves
; guilt over the deed, and, over a crime, fear of the one who could tell while the secret stands. A
; loss leaves distress until it is made good, a bereavement or desertion grief, a disgrace shame. A
; harm or a coercion leaves a passing fear: a man stands in fear of another only while that man holds
; a threat over him (thinks/threatened-think.mc).
(define-table reactions (fields category pov kind focus weight course span by)
  (record wrong-act         patient [k anger]       actor   0.8 held    2160.0 gravity)
  (record wrong-act         patient [k distress]    act     0.6 passing 72.0   _)
  (record wrong-act         patient [k humiliation] actor   0.5 held    720.0  _)
  (record wrong-act         actor   [k guilt]       act     1.0 held    720.0  grave-holds)
  (record wrong-act         actor   [k fear]        act     0.6 passing 168.0  _)
  (record wrong-act         actor   [k fear]        patient 0.7 held    0.0    crime)
  (record wrong-act         witness [k distress]    act     0.4 passing 24.0   _)
  (record wrong-act         witness [k fear]        actor   0.4 passing 48.0   _)
  (record wrong-act         witness [k anger]       actor   0.6 held    1440.0 felt-for)
  (record harm-act          patient [k fear]        actor   1.0 passing 168.0  _)
  (record harm-act          actor   [k fear]        act     0.6 passing 168.0  _)
  (record harm-act          witness [k fear]        actor   0.5 passing 48.0   felt-for)
  (record appropriation-act patient [k anger]       actor   0.7 held    2160.0 gravity)
  (record appropriation-act patient [k distress]    act     0.6 held    1440.0 _)
  (record appropriation-act actor   [k fear]        patient 0.6 held    0.0    crime)
  (record appropriation-act witness [k distress]    act     0.3 passing 24.0   _)
  (record suffer-loss-act   patient [k anger]       actor   0.5 passing 72.0   _)
  (record suffer-loss-act   patient [k distress]    act     0.7 held    1440.0 _)
  (record coercion-act      patient [k fear]        actor   0.8 passing 168.0  _)
  (record coercion-act      patient [k anger]       actor   0.7 passing 72.0   _)
  (record coercion-act      actor   [k guilt]       act     0.8 held    720.0  grave-holds)
  (record coercion-act      witness [k fear]        actor   0.4 passing 48.0   _)
  (record slight-act        patient [k anger]       actor   0.4 passing 8.0    _)
  (record slight-act        patient [k contempt]    actor   0.4 passing 48.0   _)
  (record slight-act        patient [k humiliation] actor   0.3 held    336.0  _)
  (record slight-act        actor   [k pride]       self    0.3 passing 24.0   _)
  (record slight-act        witness [k contempt]    actor   0.3 passing 24.0   _)
  (record rivalrous-act     patient [k envy]        actor   0.6 held    720.0  _)
  (record rivalrous-act     patient [k contempt]    actor   0.4 passing 48.0   _)
  (record rivalrous-act     witness [k envy]        actor   0.3 passing 24.0   _)
  (record betray-act        patient [k anger]       actor   0.7 passing 24.0   _)
  (record betray-act        patient [k grief]       actor   0.8 held    8760.0 _)
  (record betray-act        actor   [k guilt]       act     1.0 held    720.0  grave-holds)
  (record betray-act        actor   [k fear]        patient 0.7 held    0.0    _)
  (record betray-act        witness [k contempt]    actor   0.4 passing 48.0   _)
  (record betray-act        witness [k joy]         act     0.0 passing 48.0   _)
  (record betray-act        witness [k pride]       self    0.0 passing 48.0   _)
  (record degrade-act       patient [k shame]       act     0.8 held    720.0  _)
  (record degrade-act       patient [k anger]       actor   0.6 passing 168.0  _)
  (record degrade-act       patient [k humiliation] actor   0.8 held    720.0  _)
  (record degrade-act       actor   [k pride]       self    0.3 passing 24.0   _)
  (record degrade-act       witness [k contempt]    actor   0.3 passing 24.0   _)
  (record expose-act        patient [k shame]       act     0.9 held    1440.0 _)
  (record expose-act        patient [k humiliation] actor   0.9 held    1440.0 _)
  (record expose-act        actor   [k fear]        patient 0.5 passing 168.0  _)
  (record repudiation-act   patient [k shame]       act     1.0 held    2160.0 _)
  (record repudiation-act   patient [k grief]       actor   0.9 held    8760.0 _)
  (record repudiation-act   witness [k contempt]    patient 0.4 passing 96.0   _)
  (record abandonment-act   patient [k grief]       actor   0.9 held    8760.0 _)
  (record abandonment-act   patient [k distress]    act     0.6 passing 168.0  _)
  (record abandonment-act   patient [k shame]       act     0.5 held    720.0  _)
  (record abandonment-act   actor   [k guilt]       act     0.9 held    720.0  grave-holds)
  (record abandonment-act   witness [k distress]    act     0.3 passing 48.0   _)
  (record abandonment-act   witness [k anger]       actor   0.6 held    1440.0 felt-for)
  (record provision-act     patient [k gratitude]   actor   0.6 passing 168.0  _)
  (record honour-act        patient [k pride]       self    0.6 passing 168.0  _)
  (record honour-act        patient [k gratitude]   actor   0.6 passing 168.0  _)
  (record honour-act        patient [k admiration]  actor   0.6 passing 168.0  _)
  (record honour-act        actor   [k pride]       self    0.4 passing 72.0   _)
  (record honour-act        witness [k affection]   actor   0.3 passing 48.0   _)
  (record found-dead-act    actor   [k surprise]    patient 0.9 passing 0.1    _)
  (record found-dead-act    actor   [k distress]    patient 0.6 passing 6.0    _)
  (record gore-act          witness [k disgust]     actor   0.9 passing 0.1    _))

; (react ?category ?pov ?actor ?patient ?act) - what @self feels, at ?pov, over the act ?act construed
; as ?category: every reactions row of the two.
(define-func react (?category ?pov ?actor ?patient ?act)
  (bind (act-severity ?act) ?severity)
  (for-each-row reactions [/category ?row-category] [/pov ?row-pov] [/kind ?kind] [/focus ?role]
                          [/weight ?weight] [/course ?course] [/span ?span] [/by ?by]
    (if (and (eq ?row-category ?category) (eq ?row-pov ?pov))
        (then
          (bind (cond (case (eq ?role actor) ?actor)
                      (case (eq ?role patient) ?patient)
                      (case (eq ?role self) @self)
                      (else ?act)) ?focus)
          (bind (cond (case (eq ?by felt-for) (* ?weight (felt-for ?patient)))
                      (case (or (eq ?by gravity) (eq ?by grave-holds))
                        (* ?weight (/ ?severity k-gravest-wrong-severity)))
                      (case (and (eq ?by crime) (not (and (crime-act ?act) (could-tell ?patient ?act))))
                        0.0)
                      (else ?weight)) ?felt)
          (bind (cond (case (eq ?by gravity) (* ?span ?severity))
                      (case (and (eq ?by grave-holds) (>= ?severity k-ordinary-wrong-severity)) 0.0)
                      (else ?span)) ?felt-span)
          (if (or (is-object ?focus) (is-belief ?focus))
              (then (feel ?kind ?focus ?felt (eq ?course held) ?felt-span ?category @nothing @nothing)))))))

(reflex {?actor wrong-act @self ?wrong-act}
  (effects (react wrong-act patient ?actor @self ?wrong-act)))

; A wrong done openly within the law, a disinheritance, has nothing the man it was done to could expose.
(reflex {@self wrong-act ?patient ?wrong-act}
  (effects (react wrong-act actor @self ?patient ?wrong-act)))

(reflex {?actor wrong-act ?patient ?wrong-act}
  (effects (react wrong-act witness ?actor ?patient ?wrong-act)))

(reflex {?actor harm-act @self ?harm-act}
  (effects (react harm-act patient ?actor @self ?harm-act)))

(reflex {@self harm-act ?patient ?harm-act}
  (effects (react harm-act actor @self ?patient ?harm-act)))

(reflex {?actor harm-act ?patient ?harm-act}
  (effects
    (react harm-act witness ?actor ?patient ?harm-act)
    (feel-for-misfortune ?patient ?harm-act ?actor)))

; -- misfortune-act (something bad befalling a man with no actor - his health failing, his death).
; The agent slot is what befell him.
(reflex {?befallen misfortune-act ?victim ?misfortune-act}
  (effects (feel-for-misfortune ?victim ?misfortune-act @nothing)))

(reflex {?actor appropriation-act @self ?appropriation-act}
  (effects (react appropriation-act patient ?actor @self ?appropriation-act)))

(reflex {@self appropriation-act ?patient ?appropriation-act}
  (effects (react appropriation-act actor @self ?patient ?appropriation-act)))

(reflex {?actor appropriation-act ?patient ?appropriation-act}
  (effects (react appropriation-act witness ?actor ?patient ?appropriation-act)))

; -- suffer-loss-act (patient lost something - a theft, ruin). The agent slot is the one who took it,
; often unknown. A bystander feels for a patient he knows as a person; the thief's own @unknown
; victim is no one to feel for.
(reflex {?taker suffer-loss-act @self ?suffer-loss-act}
  (effects (react suffer-loss-act patient ?taker @self ?suffer-loss-act)))

(reflex {?taker suffer-loss-act ?patient ?suffer-loss-act}
  (when (is-a ?patient [k human]))
  (effects (feel-for-misfortune ?patient ?suffer-loss-act ?taker)))

(reflex {?actor coercion-act @self ?coercion-act}
  (effects (react coercion-act patient ?actor @self ?coercion-act)))

(reflex {@self coercion-act ?patient ?coercion-act}
  (effects (react coercion-act actor @self ?patient ?coercion-act)))

(reflex {?actor coercion-act ?patient ?coercion-act}
  (effects (react coercion-act witness ?actor ?patient ?coercion-act)))

; -- slight-act (insult / mock / lesser affront). A single insult's humiliation habituates in two
; weeks, but a feeling felt again over a new insult adds to it, so repeated insult builds a grudge.
(reflex {?actor slight-act @self ?slight-act}
  (effects (react slight-act patient ?actor @self ?slight-act)))

(reflex {@self slight-act ?patient ?slight-act}
  (effects (react slight-act actor @self ?patient ?slight-act)))

(reflex {?actor slight-act ?patient ?slight-act}
  (effects
    (react slight-act witness ?actor ?patient ?slight-act)
    (witness-aversion ?actor [k slight-act] ?slight-act)))

; -- rivalrous-act (actor positionally outcompetes patient): the loser feels the loss; the winner
; takes the prize, not the emotional payoff.
(reflex {?actor rivalrous-act @self ?rivalrous-act}
  (effects (react rivalrous-act patient ?actor @self ?rivalrous-act)))

(reflex {?actor rivalrous-act ?patient ?rivalrous-act}
  (effects (react rivalrous-act witness ?actor ?patient ?rivalrous-act)))

; -- betray-act (broken trust). Faith broken is felt on trust, hard, and on care a little; the anger
; cools warmth, and a friendship whose liking goes lapses with it (thinks/classify/classify-friend.mc).
(reflex {?actor betray-act @self ?betray-act}
  (when (dirty-born))
  (effects
    (react betray-act patient ?actor @self ?betray-act)
    (feel-stance ?actor [k trust] k-betrayed-trust-felt ?betray-act)
    (feel-stance ?actor [k care] k-betrayed-care-felt ?betray-act)))

; A betrayal whose construed act is a LOVER belief, an affair, also leaves contempt for the interloper
; and humiliation at the partner's hands, which the non-lethal recourse rules (affair-fallout) read.
(reflex {?partner betray-act @self {?partner lover ?interloper}}
  (effects
    (feel [k contempt] ?interloper 0.6 @false 120.0 betray-act @nothing @nothing)
    (feel [k humiliation] ?partner 0.8 @true 720.0 betray-act @nothing @nothing)))

(reflex {@self betray-act ?patient ?betray-act}
  (effects (react betray-act actor @self ?patient ?betray-act)))

; A witness feels contempt for the betrayer; the sadist's trait_affect rows turn it into
; schadenfreude, joy and pride from nothing where the contempt goes.
(reflex {?actor betray-act ?patient ?betray-act}
  (effects (react betray-act witness ?actor ?patient ?betray-act)))

; -- degrade-act (a deliberated PUBLIC put-down): the audience makes the injury a disgrace.
(reflex {?actor degrade-act @self ?degrade-act}
  (effects (react degrade-act patient ?actor @self ?degrade-act)))

(reflex {@self degrade-act ?patient ?degrade-act}
  (effects (react degrade-act actor @self ?patient ?degrade-act)))

(reflex {?actor degrade-act ?patient ?degrade-act}
  (effects (react degrade-act witness ?actor ?patient ?degrade-act)))

(reflex {?actor expose-act @self ?expose-act}
  (effects (react expose-act patient ?actor @self ?expose-act)))

(reflex {@self expose-act ?patient ?expose-act}
  (effects (react expose-act actor @self ?patient ?expose-act)))

; -- repudiation-act (a husband puts an adulterous wife away): the disgrace lands on the PATIENT;
; third parties side with the wronged husband, so their contempt targets HER.
(reflex {?actor repudiation-act @self ?repudiation-act}
  (when (dirty-born))
  (effects
    (react repudiation-act patient ?actor @self ?repudiation-act)
    (feel-stance ?actor [k care] k-forsaken-care-felt ?repudiation-act)))

(reflex {?actor repudiation-act ?patient ?repudiation-act}
  (effects (react repudiation-act witness ?actor ?patient ?repudiation-act)))

(reflex {?actor abandonment-act @self ?abandonment-act}
  (when (dirty-born))
  (effects
    (react abandonment-act patient ?actor @self ?abandonment-act)
    (feel-stance ?actor [k care] k-forsaken-care-felt ?abandonment-act)))

(reflex {@self abandonment-act ?patient ?abandonment-act}
  (effects (react abandonment-act actor @self ?patient ?abandonment-act)))

(reflex {?actor abandonment-act ?patient ?abandonment-act}
  (effects (react abandonment-act witness ?actor ?patient ?abandonment-act)))

(reflex {?actor provision-act @self ?provision-act}
  (effects (react provision-act patient ?actor @self ?provision-act)))

(reflex {?actor honour-act @self ?honour-act}
  (effects (react honour-act patient ?actor @self ?honour-act)))

(reflex {@self honour-act ?patient ?honour-act}
  (effects (react honour-act actor @self ?patient ?honour-act)))

; Coming upon a dead man shocks him: surprise at its strongest, and distress at what he saw.
(reflex {@self found-dead-act ?dead ?found-dead-act}
  (effects (react found-dead-act actor @self ?dead ?found-dead-act)))

; Blood and a weapon in a body disgust him, the blood and the weapon what he is disgusted at.
(reflex {?gore gore-act ?body ?gore-act}
  (effects (react gore-act witness ?gore ?body ?gore-act)))

(reflex {?actor honour-act ?patient ?honour-act}
  (effects (react honour-act witness ?actor ?patient ?honour-act)))

; Grief for one lost to death whom @self loved: held, habituating over about a year. A feeling about
; another's misfortune, per band of @self's stance toward him: its weight and the hours it passes
; over. The band of care that is attachment, love. Anger at the man who brought death on one he
; grieves is a grievance; at one who harmed a man he is only sorry for, a passing anger.
(define-const k-grief-weight 1.0)

(define-const k-grief-habituation-hours 8760.0)

(define-const k-misfortune-weight 0.3)

(define-const k-misfortune-feeling-hours 24.0)

(define-const k-deep-care-band 2.0)

(define-const k-grieved-anger-weight 0.8)

(define-const k-grieved-anger-hours 2160.0)

(define-const k-sorry-anger-weight 0.4)

; How sorry @self is for a friend who told him of a misfortune, when he holds the friend to love the
; one it befell, or only to cherish him, and for how many hours.
(define-const k-friend-deep-loss-weight 0.4)

(define-const k-friend-deep-loss-hours 24.0)

(define-const k-friend-loss-weight 0.3)

(define-const k-friend-loss-hours 12.0)

; (feel-for-misfortune ?victim ?misfortune ?actor) - what @self feels about the misfortune ?misfortune
; (a belief: an illness, a death, a harm, a loss) befalling ?victim, however he came to know it, and
; about ?actor, who brought it about (@nothing when nobody did) - by his own affect toward ?victim
; alone, never by a tie: a man who wishes his daughter ill does not grieve her, a woman who still loves
; the husband who put her away does. For ?victim: grief, when it is his death and @self loved him
; (care at k-deep-care-band) - the loss of an attachment, which liking alone is not; else sympathy for
; one he cares for or likes; joy for one he wishes ill, contempt for one he despises, relief for one he
; fears - several at once. A man dead is no threat and tells no one: the fear @self held of him ends.
; A harm to a man he already holds dead is felt through his death, so ?victim is felt for once. A
; victim he bears no feeling moves him only through the friend who told him (friend-loss). What he
; feels for ?victim moves him toward ?actor (feel-toward-actor). A death he brought about himself moves
; nothing new: he felt it at the deed.
(define-func feel-for-misfortune (?victim ?misfortune ?actor)
  (bind (stance-band ?victim [k care]) ?care)
  (bind (stance-band ?victim [k warmth]) ?warmth)
  (bind (stance-band ?victim [k esteem]) ?esteem)
  (bind (stance-band ?victim [k dread]) ?dread)
  (bind (> ?dread 0.0) ?feared)
  (bind (and (< ?esteem 0.0) (<= ?care 0.0)) ?despised)
  (bind (and (>= ?care 0.0) (or (> ?care 0.0) (> ?warmth 0.0))) ?fond)
  (bind (and ?fond (>= ?care k-deep-care-band)) ?deep)
  (bind (death-misfortune ?misfortune) ?death)
  (bind (and ?death ?deep) ?grieves)
  (bind (max ?care ?warmth) ?fondness)
  (bind (and ?death (killed-by-self ?victim)) ?his-deed)
  (if ?death (then (end-where ?fear {@self emotion [k fear] ?victim} (feeling-held ?fear))))
  (if (and (not ?his-deed) (or ?death (unsubstantial (any {?victim condition [k dead]}))))
      (then
        (cond
          (case ?grieves
            (feel [k grief] ?victim k-grief-weight @true k-grief-habituation-hours @nothing @nothing @nothing))
          (case ?fond
            (feel [k sympathy] ?victim (* k-misfortune-weight ?fondness) @false
                  (* k-misfortune-feeling-hours ?fondness) @nothing @nothing @nothing))
          (case (< ?care 0.0)
            (feel [k joy] ?victim (* k-misfortune-weight (- 0.0 ?care)) @false
                  (* k-misfortune-feeling-hours (- 0.0 ?care)) @nothing @nothing @nothing)))
        (if ?despised
            (then (feel [k contempt] ?victim (* k-misfortune-weight (- 0.0 ?esteem)) @false
                        (* k-misfortune-feeling-hours (- 0.0 ?esteem)) @nothing @nothing @nothing)))
        (if ?feared
            (then (feel [k relief] ?victim (* k-misfortune-weight ?dread) @false
                        (* k-misfortune-feeling-hours ?dread) @nothing @nothing @nothing)))
        (if (not (or ?fond ?despised ?feared (neq ?care 0.0)))
            (then (friend-loss ?victim ?misfortune)))))
  (if (and (not ?his-deed) (is-object ?actor))
      (then (feel-toward-actor ?victim ?actor))))

; (killed-by-self ?victim) - @self killed ?victim: a kill of his on him among his crimes.
(define-func killed-by-self (?victim)
  (bind @false ?killed)
  (for-each ?crime (crimes-done)
    (if (and (is-a ?crime.label [k kill]) (eq ?crime.target ?victim))
        (then (bind @true ?killed) (break))))
  ?killed)

; (death-misfortune ?misfortune) - the misfortune ?misfortune is a death: a condition dead, the act of
; dying or a killing.
(define-func death-misfortune (?misfortune)
  (or (and (is-kind ?misfortune.target) (is-a ?misfortune.target [k dead]))
      (is-a ?misfortune.label [k DIE])
      (is-a ?misfortune.label [k kill])))

; (feel-toward-actor ?victim ?actor) - what @self feels for ?victim, whatever it was felt over, moves him
; toward ?actor, who brought a misfortune on him: a grievance against the man who harmed one he
; grieves, anger at one who harmed a man he is sorry for, gratitude to the man who harmed one whose
; misfortune gladdened or relieved him.
(define-func feel-toward-actor (?victim ?actor)
  (cond
    (case (substantial (any {@self emotion [k grief] ?victim}))
      (feel [k anger] ?actor k-grieved-anger-weight @true k-grieved-anger-hours @nothing @nothing @nothing))
    (case (substantial (any {@self emotion [k sympathy] ?victim}))
      (feel [k anger] ?actor k-sorry-anger-weight @false k-misfortune-feeling-hours @nothing @nothing @nothing))
    (case (substantial (any {@self emotion [k joy|relief] ?victim}))
      (feel [k gratitude] ?actor k-sorry-anger-weight @false k-misfortune-feeling-hours @nothing @nothing @nothing))))

; (friend-loss ?victim ?misfortune) - @self, who bears ?victim no feeling, was told of the misfortune by
; one he cares for or likes, whom he holds to have cared for ?victim: he is sorry for the friend, the
; more if he holds that he loved him, as a courtesy to him. Told by anyone else, or by one he holds
; to have felt nothing for ?victim, he feels nothing.
(define-func friend-loss (?victim ?misfortune)
  (bind (what-teller ?misfortune) ?teller)
  (if (and (is-object ?teller)
           (neq ?teller ?victim)
           (or (> (stance-band ?teller [k care]) 0.0) (> (stance-band ?teller [k warmth]) 0.0)))
      (then
        (cond
          (case (substantial (any {?teller love ?victim}))
            (feel [k sympathy] ?teller k-friend-deep-loss-weight @false k-friend-deep-loss-hours
                  @nothing @nothing @nothing))
          (case (substantial (any {?teller cherish ?victim}))
            (feel [k sympathy] ?teller k-friend-loss-weight @false k-friend-loss-hours
                  @nothing @nothing @nothing))))))

; How strongly @self feels a wrong done to ?patient, 0..1: at full for his kin - a wrong to his blood,
; whatever else he feels for him - and for one he loves; at part for one he cherishes; a stranger, or
; one he only knows, only through his compassion, a little; nothing for one he wishes ill.
(define-const k-kin-felt-for 1.0)

(define-const k-love-felt-for 1.0)

(define-const k-cherish-felt-for 0.6)

(define-const k-stranger-felt-for 0.4)

; (could-tell ?patient ?act) - ?patient, the one ?act was done to, lives to tell of it: @self holds him
; not dead, and ?act did not kill him.
(define-func could-tell (?patient ?act)
  (and (is-object ?patient)
       (unsubstantial (any {?patient condition [k dead]}))
       (not (is-a ?act.label [k kill]))))

; (felt-for ?patient) - how strongly @self feels a wrong done to ?patient; 1 when ?patient is no one.
(define-func felt-for (?patient)
  (bind (stance-band ?patient [k care]) ?care)
  (any {@self compassion ?compassion=0.5})
  (cond
    (case (not (is-object ?patient)) 1.0)
    (case (kin-to ?patient) k-kin-felt-for)
    (case (>= ?care k-deep-care-band) k-love-felt-for)
    (case (> ?care 0.0) k-cherish-felt-for)
    (case (< ?care 0.0) 0.0)
    (else (* k-stranger-felt-for ?compassion))))

; (kin-to ?person) - @self holds ?person of his blood.
(define-func kin-to (?person)
  (substantial (any {@self (labels-named-under [k blood-kin]) ?person})))
