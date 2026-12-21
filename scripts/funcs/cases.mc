; ----------------------------------------------------------------------------
; The law's cases (open-case, rules/tasks/report-crime-task.mc): each kept with its evidence box in
; the evidence room.
; ----------------------------------------------------------------------------

; (evidence-room) - where the law keeps its evidence boxes: a room of the level's police station.
(define-func evidence-room ()
  (bind @nothing ?evr-room)
  (for-each ?evr-part (spatial (head (env-entities police-station)) rooms /env)
    (if (is-a ?evr-part room) (then (bind ?evr-part ?evr-room))))
  ?evr-room)

; (open-report-case ?focus) - a report of the crime ?focus names is made, and with a player in the
; world the law opens its case: its victim ?focus when @self holds him dead, else @self, whom the culprit ?focus
; wronged.
(define-func /inline open-report-case (?focus)
  (if (substantial (the-player))
      (then (open-case ?focus (flip (substantial (any {?focus condition dead})) ?focus @self) evidence-box
                       (evidence-room)))))

; ----------------------------------------------------------------------------
; CRIME SCENES. The host gives the player a crime's scene the first time he enters it: the room it takes to hold
; the dead man and the evidence the crime left (crime-evidence), or the building he lies in.
; ----------------------------------------------------------------------------

; (murdered-body ?man) - ?man lies dead by violence.
(define-func murdered-body (?mb-man)
  (and (not (alive ?mb-man)) (is-a (attr ?mb-man death-cause) violence)))

; (crime-victim ?after) - the next man murdered after ?after (@nothing for the first), whose scene the player may
; come upon; @nothing past the last.
(define-func /crime-victim crime-victim (?cv-after)
  (bind @nothing ?cv-next)
  (bind (not (substantial ?cv-after)) ?cv-passed)
  (for-each ?cv-man (env-entities human)
    (if (and ?cv-passed (murdered-body ?cv-man))
        (then (bind ?cv-man ?cv-next) (break)))
    (if (eq ?cv-man ?cv-after) (then (bind @true ?cv-passed))))
  ?cv-next)

; (crime-scene ?victim ?after) - the next thing the scene of the crime against ?victim must hold after ?after
; (@nothing for the first): the building he lies in, alone; out of doors his body, then each piece of its evidence.
; @nothing past the last.
(define-func /crime-scene crime-scene (?cs-victim ?cs-after)
  (bind (spatial ?cs-victim building /env) ?cs-building)
  (bind (unsubstantial ?cs-after) ?cs-first)
  (bind @nothing ?cs-next)
  (cond (case (and (substantial ?cs-building) ?cs-first) (bind ?cs-building ?cs-next))
        (case (substantial ?cs-building) (bind @nothing ?cs-next))
        (case ?cs-first (bind ?cs-victim ?cs-next))
        (else
          (bind (eq ?cs-after ?cs-victim) ?cs-passed)
          (for-each ?cs-thing (attr-values ?cs-victim crime-evidence)
            (if ?cs-passed (then (bind ?cs-thing ?cs-next) (break)))
            (if (eq ?cs-thing ?cs-after) (then (bind @true ?cs-passed))))))
  ?cs-next)

; (discover-crime ?victim) - the player comes upon the scene of the crime against ?victim: a case is opened of it,
; @self, the player, its reporter, unless the law has one.
(define-func /discover-crime discover-crime (?dc-victim)
  (open-case ?dc-victim ?dc-victim evidence-box (evidence-room)))

; ----------------------------------------------------------------------------
; THE PLAYER'S EVIDENCE. The host files what the player sends to a case's evidence box and lifts the
; prints he dusts into it through these, and reads the box and each piece's find back by them.
; ----------------------------------------------------------------------------

; (found-place ?thing) - where ?thing is found lying: the road under it, else its building, else its town.
(define-func found-place (?fpl-thing)
  (bind (road-underfoot ?fpl-thing) ?fpl-place)
  (if (unsubstantial ?fpl-place) (then (bind (spatial ?fpl-thing building /env) ?fpl-place)))
  (if (unsubstantial ?fpl-place) (then (bind (spatial ?fpl-thing town /env) ?fpl-place)))
  ?fpl-place)

; (stamp-find ?evidence ?lying) - ?evidence is found now, where ?lying lies, unless it was found before or is no
; thing a find is kept of.
(define-func stamp-find (?sf-evidence ?sf-lying)
  (if (and (has-attr ?sf-evidence found-at) (unsubstantial (attr ?sf-evidence found-at)))
      (then
        (set-attr ?sf-evidence found-at (time seconds))
        (bind (found-place ?sf-lying) ?sf-place)
        (if (substantial ?sf-place) (then (set-attr ?sf-evidence found-on ?sf-place))))))

; (file-evidence ?thing ?box) - ?thing is filed in the case's evidence box ?box, out of sight: found now, where it is,
; unless it was found before - a thing the player picked up was found where he picked it up - and let go of by
; whoever held it: the weapon a dead man's back grips, a man who had it stowed about him.
(define-func /file-evidence file-evidence (?fe-thing ?fe-box)
  (stamp-find ?fe-thing ?fe-thing)
  (if (substantial (spatial ?fe-thing gripped-by /env))
      (then (spatial-write ?fe-thing gripped-by @nothing /env)))
  (spatial-write ?fe-thing in-stack ?fe-box /env)
  (set-hidden ?fe-thing @true)
  @true)

; (picked-up ?thing) - the player picks ?thing up where it lies: it is found now, there, unless it was found before.
(define-func /picked-up picked-up (?pu-thing)
  (stamp-find ?pu-thing ?pu-thing)
  @true)

; (take-evidence ?thing ?taker) - ?thing comes out of its evidence box and is stowed about ?taker, out of sight.
(define-func /take-evidence take-evidence (?te-thing ?te-taker)
  (spatial-write ?te-thing gripped-by ?te-taker /env)
  (set-hidden ?te-thing @true)
  @true)

; (lift-print ?thing ?index ?box) - print ?index of ?thing's fingerprints is lifted onto a card, found where
; ?thing lies, and filed in the case's evidence box ?box, ?thing found with it; the lift.
(define-func /lift-print lift-print (?lp-thing ?lp-index ?lp-box)
  (create-entity fingerprint-lift (spatial ?lp-box space /env)): ?lp-lift
  (add-attr-item ?lp-lift fingerprints (nth ?lp-index (attr-values ?lp-thing fingerprints)))
  (set-attr ?lp-lift lifted-from ?lp-thing)
  (set-attr ?lp-lift print-index ?lp-index)
  (stamp-find ?lp-thing ?lp-thing)
  (stamp-find ?lp-lift ?lp-thing)
  (spatial-write ?lp-lift in-stack ?lp-box /env)
  ?lp-lift)

; (evidence-filed ?box ?after) - the next thing filed in the evidence box ?box after ?after, @nothing for the
; first; @nothing past the last.
(define-func /evidence evidence-filed (?ef-box ?ef-after)
  (bind @nothing ?ef-next)
  (bind (not (substantial ?ef-after)) ?ef-passed)
  (for-each ?ef-thing (spatial ?ef-box items /env)
    (if ?ef-passed (then (bind ?ef-thing ?ef-next) (break)))
    (if (eq ?ef-thing ?ef-after) (then (bind @true ?ef-passed))))
  ?ef-next)

; (printed-man ?after) - the next man the police have printed after ?after, @nothing for the first; @nothing
; past the last.
(define-func /printed printed-man (?pm-after)
  (bind @nothing ?pm-next)
  (bind (not (substantial ?pm-after)) ?pm-passed)
  (for-each ?pm-man (env-entities human)
    (if (and ?pm-passed (substantial (attr ?pm-man printed-at))) (then (bind ?pm-man ?pm-next) (break)))
    (if (eq ?pm-man ?pm-after) (then (bind @true ?pm-passed))))
  ?pm-next)

; (lift-source ?thing) and (lift-index ?thing) - the thing a lift's print was lifted from and its place among
; that thing's prints; @nothing for anything but a lift.
(define-func /lift-source lift-source (?ls-thing)
  (cond (case (is-a ?ls-thing fingerprint-lift) (attr ?ls-thing lifted-from))
        (else @nothing)))

(define-func /lift-index lift-index (?li-thing)
  (cond (case (is-a ?li-thing fingerprint-lift) (attr ?li-thing print-index))
        (else @nothing)))

; (found-on ?thing) and (found-at ?thing) - where and when a piece of evidence was found; @nothing for a thing no
; find is kept of.
(define-func /found-on found-on (?fo-thing)
  (cond (case (has-attr ?fo-thing found-on) (attr ?fo-thing found-on))
        (else @nothing)))

(define-func /found-at found-at (?fa-thing)
  (cond (case (has-attr ?fa-thing found-at) (attr ?fa-thing found-at))
        (else @nothing)))

; ----------------------------------------------------------------------------
; THE CORONER. What the coroner finds of a dead man the player comes on: how he died, the hour he died
; in and where he lies; and whether a thing, or the man himself, can have caused such a death.
; ----------------------------------------------------------------------------

; (coroner-cause ?body) - the kind of death ?body died; @nothing for a living man or one whose death has no cause.
(define-func /coroner-cause coroner-cause (?cc-body)
  (cond (case (and (not (alive ?cc-body)) (substantial (attr ?cc-body death-cause))) (attr ?cc-body death-cause))
        (else @nothing)))

; (coroner-hour ?body) - the instant the clock hour ?body died in began, so the death lies anywhere in the
; hour the coroner names; @nothing for a living man.
(define-func /coroner-hour coroner-hour (?ch-body)
  (bind @nothing ?ch-hour)
  (if (not (alive ?ch-body))
      (then
        (bind (attr-timestamp ?ch-body condition) ?ch-died)
        (if (substantial ?ch-died)
            (then (bind (- ?ch-died (+ (seconds (minute ?ch-died) min) (second ?ch-died))) ?ch-hour)))))
  ?ch-hour)

; (coroner-place ?body) - where ?body lies: the road under him, else his building, else his town; @nothing
; for a living man.
(define-func /coroner-place coroner-place (?cp-body)
  (cond (case (alive ?cp-body) @nothing)
        (else (found-place ?cp-body))))

; (coroner-weapon ?body) - the weapon left in ?body: the first thing a part of him grips that can have caused
; his death; @nothing for a living man, or when no such thing is in him.
(define-func /coroner-weapon coroner-weapon (?cw-body)
  (bind @nothing ?cw-weapon)
  (bind (coroner-cause ?cw-body) ?cw-cause)
  (if (substantial ?cw-cause)
      (then
        (for-each ?cw-thing (spatial ?cw-body hold /env)
          (if (means-fits ?cw-cause ?cw-thing)
              (then (bind ?cw-thing ?cw-weapon) (break))))))
  ?cw-weapon)

; (means-fits ?cause ?thing) - ?thing, a thing or a man, can have caused a death of the kind ?cause by a row of
; cause-means.
(define-func /means-fits means-fits (?mf-cause ?mf-thing)
  (bind @false ?mf-fits)
  (for-each-row cause-means /(cause ?mf-row-cause) /(means ?mf-row-means)
    (if (and (is-a ?mf-cause ?mf-row-cause) (means-is ?mf-thing ?mf-row-means))
        (then (bind @true ?mf-fits) (break))))
  ?mf-fits)

; (act-fits ?cause ?act) - a deed of the label ?act, done to a man, can have caused a death of the kind ?cause by a row
; of cause-acts: a beating is no drowning.
(define-func /act-fits act-fits (?af-cause ?af-act)
  (bind @false ?af-fits)
  (for-each-row cause-acts /(cause ?af-row-cause) /(act ?af-row-act)
    (if (and (is-a ?af-cause ?af-row-cause) (eq ?af-act ?af-row-act))
        (then (bind @true ?af-fits) (break))))
  ?af-fits)

; (act-cause ?act) - the kind of violence a deed of the label ?act kills by: its row of cause-acts; @nothing for a
; deed of none.
(define-func act-cause (?ac-act)
  (bind @nothing ?ac-cause)
  (for-each-row cause-acts /(cause ?ac-row-cause) /(act ?ac-row-act)
    (if (eq ?ac-act ?ac-row-act)
        (then (bind ?ac-row-cause ?ac-cause) (break))))
  ?ac-cause)

; (means-is ?thing ?means) - ?thing is of the kind ?means names, or carries the flag it names.
(define-func means-is (?mi-thing ?mi-means)
  (cond (case (is-a ?mi-means flag) (has-flag ?mi-thing ?mi-means))
        (else (is-a ?mi-thing ?mi-means))))

; ----------------------------------------------------------------------------
; MOTIVES (GrymEngine Docs/case_accusation_plan.md 2.5, 2.7). The case board offers a motive where the claims
; its cards make add up to one, and grows it as more are strung to it. A CLAIM is what a card says: a label and
; its subject, target and auxiliary, each a man or a thing as the board knows him, or a value, @nothing where it
; says none. A MOTIVE is the motivation it is of - a motivation's label, or the kind it is read of - the man who
; holds it and the man it is against. Which motivations can move a man to the crime is the rulebook's, read
; above the crime's act; these say which claim founds a motive, gives the cause it is due to, or backs it.
; ----------------------------------------------------------------------------

; (crime-against ?victim) - the act the crime against the dead ?victim is: a murder is a kill; @nothing for no crime.
(define-func /crime-act crime-against (?ca-victim)
  (cond (case (murdered-body ?ca-victim) kill)
        (else @nothing)))

; (crime-charge ?victim) - the charge the crime against the dead ?victim is laid as: murder; @nothing for no crime.
(define-func crime-charge (?cc-victim)
  (cond (case (murdered-body ?cc-victim) murder)
        (else @nothing)))

; (document-claim ?document ?index) - the claim at ?index, from 0, the document ?document makes, as written: its
; writer @i, its reader @you; @nothing past the last, and for a thing with nothing written on it. A steamer ticket
; claims its passenger is leaving.
(define-func /document-claim document-claim (?dcl-document ?dcl-index)
  (bind @nothing ?dcl-claim)
  (if (and (has-attr ?dcl-document writing) (substantial (attr ?dcl-document writing)))
      (then
        (bind (attr ?dcl-document writing) ?dcl-said)
        (cond (case (is-a ?dcl-document ferry-ticket)
                (if (= ?dcl-index 0) (then (bind (ticket-claim ?dcl-said) ?dcl-claim))))
              (else
                (bind 0 ?dcl-at)
                (for-each ?dcl-part (msg-payload ?dcl-said)
                  (if (= ?dcl-at ?dcl-index) (then (bind ?dcl-part ?dcl-claim) (break)))
                  (bind (+ ?dcl-at 1) ?dcl-at))))))
  ?dcl-claim)

; (ticket-claim ?said) - what a steamer ticket written ?said claims: its passenger is leaving.
(define-func ticket-claim (?tc-said)
  (doc-table-match ?tc-said ferry-ticket-doc-table /(passenger ?tc-passenger))
  {?tc-passenger emigrate})

; (motive-founded-by ?motive ?label ?subject ?target ?auxiliary) - [<holder> <focus>] when the claim founds a
; motive of ?motive: it is that motivation, held by its subject against its target - {Edwin terms Walter} - or a
; feeling of that kind, held against its auxiliary - {Edwin emotion anger Walter}; @nothing when it founds none.
; Of no motive (@nothing), whether the claim can found any: of a label that can (founds-motive), held against a man.
(define-func /motive-founded-by motive-founded-by (?mfb-motive ?mfb-label ?mfb-subject ?mfb-target ?mfb-auxiliary)
  (cond (case (unsubstantial ?mfb-motive)
          (and (founds-motive ?mfb-label) (held-against-a-man ?mfb-target ?mfb-auxiliary)))
        (case (eq ?mfb-label ?mfb-motive) [?mfb-subject ?mfb-target])
        (case (not (and (is-kind ?mfb-motive) (is-kind ?mfb-target))) @nothing)
        (case (is-a ?mfb-target ?mfb-motive) [?mfb-subject ?mfb-auxiliary])
        (else @nothing)))

; (founds-motive ?label) - a claim of ?label can found a motive: it is a motivation, or an act that leaves a
; feeling held in someone it is done to, done by or seen by (the reactions table).
(define-func founds-motive (?fm-label)
  (bind (has-flag ?fm-label motivation) ?fm-founds)
  (for-each-row reactions /(category ?fm-category) /(course ?fm-course)
    (if (and (eq ?fm-course held) (construed-as ?fm-label ?fm-category))
        (then (bind @true ?fm-founds) (break))))
  ?fm-founds)

; (held-against-a-man ?target ?auxiliary) - a claim's motivation is held against a man, or against one it leaves
; unsaid (a debt with no creditor named): its target, or for a feeling of a kind, its auxiliary - never a pastime's
; gaming or a job's seat.
(define-func held-against-a-man (?ham-target ?ham-auxiliary)
  (cond (case (is-kind ?ham-target) (a-man ?ham-auxiliary))
        (else (or (unsubstantial ?ham-target) (a-man ?ham-target)))))

; (a-man ?who) - ?who is a man as a claim names him: by his name, or a human.
(define-func a-man (?am-who)
  (or (is-name ?am-who) (and (is-object ?am-who) (is-a ?am-who human))))

; (between-men ?one ?other ?holder ?focus) - ?one and ?other are ?holder and ?focus, either way round, one of them
; perhaps @nothing, never both.
(define-func between-men (?bm-one ?bm-other ?bm-holder ?bm-focus)
  (or (and (same-man ?bm-one ?bm-focus) (or (same-man ?bm-other ?bm-holder) (unsubstantial ?bm-other)))
      (and (same-man ?bm-one ?bm-holder) (or (same-man ?bm-other ?bm-focus) (unsubstantial ?bm-other)))
      (and (unsubstantial ?bm-one) (or (same-man ?bm-other ?bm-holder) (same-man ?bm-other ?bm-focus)))))

; (same-man ?a ?b) - ?a and ?b, each a claim's field as the case board gives it - a world one, a name, a stranger's
; number, a kind or none - are one: of one sort and equal; a world one and a name, or a name and a stranger, are two.
(define-func same-man (?sm-a ?sm-b)
  (and (eq (is-object ?sm-a) (is-object ?sm-b)) (eq (is-name ?sm-a) (is-name ?sm-b)) (eq (is-kind ?sm-a) (is-kind ?sm-b))
       (eq ?sm-a ?sm-b)))

; What shows a motive without founding it or giving its cause: a claim of `label` whose subject is the motive's
; `whose` (holder or focus). A man set terms who means to leave rather than meet them.
(define-table motive-signs (fields motive label whose)
  (record terms emigrate focus))

; (motive-backs ?motive ?holder ?focus ?label ?subject ?target ?auxiliary) - how the claim bears on ?holder's ?motive
; against ?focus. Its ROOT, the motivation it is due to: another motivation between the two men, either way round,
; one of them perhaps unsaid - Walter owes Edwin, or owes someone, and Edwin's terms are due to it. @true when it
; backs it otherwise: the same motivation between them again, or a sign of it (motive-signs). @nothing when it does
; not bear on it.
(define-func /motive-backs motive-backs (?mb-motive ?mb-holder ?mb-focus ?mb-label ?mb-subject ?mb-target ?mb-auxiliary)
  (bind (between-men ?mb-subject ?mb-target ?mb-holder ?mb-focus) ?mb-between)
  (bind (and ?mb-between (eq ?mb-label ?mb-motive)) ?mb-backs)
  (for-each-row motive-signs /(motive ?mb-row-motive) /(label ?mb-row-label) /(whose ?mb-row-whose)
    (if (and (eq ?mb-row-motive ?mb-motive) (eq ?mb-row-label ?mb-label)
             (same-man ?mb-subject (flip (eq ?mb-row-whose focus) ?mb-focus ?mb-holder)))
        (then (bind @true ?mb-backs) (break))))
  (cond (case ?mb-backs @true)
        (case (and ?mb-between (has-flag ?mb-label motivation)) ?mb-label)
        (else @nothing)))

; The coroner's hour as a complaint says it: the half hour either side of its middle.
(define-const k-half-hour-minutes 30)

; THE COMPLAINT (GrymEngine Docs/case_accusation_plan.md 2.8). (complaint ?accused ?victim ?cause ?place ?hour ?means
; ?means-tied ?motive ?root ?opportunity) - the accusation the case board holds, as the sentences of the sworn
; complaint that says it, one a part: the charge, the cause of death, the means and whether the evidence ties the
; accused to it, the opportunity and the motive. ?hour is the instant the hour of death began; a part the board does
; not hold is @nothing, an opportunity it does not back @false, each said as what no evidence yet shows, so the complaint is
; also the list of what is missing. An accused the board holds as no one it can name is a person unknown.
(define-func /complaint complaint (?cp-accused ?cp-victim ?cp-cause ?cp-place ?cp-hour ?cp-means ?cp-means-tied
                                   ?cp-motive ?cp-root ?cp-opportunity)
  (bind (flip (a-man ?cp-accused) ?cp-accused @unknown) ?cp-who)
  (bind (cond (case (unsubstantial ?cp-hour) @nothing)
              (else (clock-interval (date ?cp-hour) (clock (hour ?cp-hour) k-half-hour-minutes) k-half-hour-minutes)))
        ?cp-when)
  (bind (cond (case (and (is-object ?cp-place) (has-attr ?cp-place address)) (attr ?cp-place address)) (else @nothing))
        ?cp-where)
  (bind (cond (case (and (substantial ?cp-where) (substantial ?cp-when))
                (formulaic complaint-charge ?cp-who ?cp-victim ?cp-when ?cp-where))
              (else (formulaic complaint-charge ?cp-who ?cp-victim)))
        ?cp-charge)
  (bind (cond (case (substantial ?cp-cause) (formulaic complaint-cause ?cp-victim ?cp-cause))
              (else (formulaic complaint-no-cause)))
        ?cp-death)
  (bind (cond (case (unsubstantial ?cp-means) (formulaic complaint-no-means))
              (case ?cp-means-tied (formulaic complaint-means ?cp-who ?cp-means))
              (else (formulaic complaint-untied-means ?cp-who ?cp-means)))
        ?cp-with)
  (bind (cond (case ?cp-opportunity (formulaic complaint-opportunity ?cp-who))
              (else (formulaic complaint-no-opportunity)))
        ?cp-there)
  (bind (cond (case (unsubstantial ?cp-motive) (formulaic complaint-no-motive))
              (case (substantial ?cp-root) (formulaic complaint-motive ?cp-who ?cp-victim ?cp-motive ?cp-root))
              (else (formulaic complaint-motive ?cp-who ?cp-victim ?cp-motive)))
        ?cp-why)
  [?cp-charge ?cp-death ?cp-with ?cp-there ?cp-why])

; THE WARRANT. (grant-warrant ?holder ?accused ?victim) - a warrant to arrest ?accused on the charge the crime against
; ?victim is laid as, issued now on a complaint strong enough, each by his name, and stowed about ?holder, the
; inspector; the warrant.
(define-func /grant-warrant grant-warrant (?gw-holder ?gw-accused ?gw-victim)
  (create-entity arrest-warrant (spatial ?gw-holder space /env)): ?gw-warrant
  (written-name ?gw-accused): ?gw-accused-name
  (written-name ?gw-victim): ?gw-victim-name
  (crime-charge ?gw-victim): ?gw-charge
  (date (time seconds)): ?gw-issued
  (set-writing ?gw-warrant (table-msg arrest-warrant-doc-table [[accused ?gw-accused-name]
                                                                [charge ?gw-charge]
                                                                [victim ?gw-victim-name]
                                                                [issued ?gw-issued]]))
  (spatial-write ?gw-warrant gripped-by ?gw-holder /env)
  (set-hidden ?gw-warrant @true)
  ?gw-warrant)

; (warrant-for ?holder ?man) - the name of the dead man whose murder a warrant ?holder carries is to arrest ?man for,
; the warrant naming ?man by his name; @nothing for none.
(define-func /warrant-for warrant-for (?wf-holder ?wf-man)
  (bind @nothing ?wf-victim)
  (bind (cond (case (has-attr ?wf-man name) (attr ?wf-man name)) (else @nothing)) ?wf-name)
  (for-each ?wf-thing (spatial ?wf-holder grip /env)
    (if (and (substantial ?wf-name) (is-a ?wf-thing arrest-warrant) (has-attr ?wf-thing writing)
             (substantial (attr ?wf-thing writing))
             (doc-table-match (attr ?wf-thing writing) arrest-warrant-doc-table /(accused ?wf-accused) /(victim ?wf-dead))
             (eq ?wf-accused ?wf-name))
        (then (bind ?wf-dead ?wf-victim) (break))))
  ?wf-victim)

; (written-name ?who) - ?who as a paper names him: a name itself, else the name he bears.
(define-func written-name (?wn-who)
  (cond (case (is-name ?wn-who) ?wn-who)
        (else (attr ?wn-who name))))
