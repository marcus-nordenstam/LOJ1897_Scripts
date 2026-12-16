; ----------------------------------------------------------------------------
; The law's cases (open-case, rules/tasks/report-crime-task.mc): each kept with its evidence box in
; the evidence room.
; ----------------------------------------------------------------------------

; (evidence-room) - where the law keeps its evidence boxes: a room of the level's police station.
(define-func evidence-room ()
  (bind @nothing ?evr-room)
  (for-each ?evr-part (spatial (head (env-entities [k police-station])) rooms /env)
    (if (is-a ?evr-part [k room]) (then (bind ?evr-part ?evr-room))))
  ?evr-room)

; (open-report-case ?focus) - a report of the crime ?focus names is made, and with a player in the
; world the law opens its case: its victim ?focus when @self holds him dead, else @self, whom the culprit ?focus
; wronged.
(define-func /inline open-report-case (?focus)
  (if (substantial (the-player))
      (then (open-case ?focus (flip (substantial (any {?focus condition [k dead]})) ?focus @self) [k evidence-box]
                       (evidence-room)))))

; ----------------------------------------------------------------------------
; CRIME SCENES. The host gives the player a crime's scene the first time he enters it: the room it takes to hold
; the dead man and the evidence the crime left (crime-evidence), or the building he lies in.
; ----------------------------------------------------------------------------

; (murdered-body ?man) - ?man lies dead by violence.
(define-func murdered-body (?mb-man)
  (and (not (alive ?mb-man)) (is-a (attr ?mb-man death-cause) [k violence])))

; (crime-victim ?after) - the next man murdered after ?after (@nothing for the first), whose scene the player may
; come upon; @nothing past the last.
(define-func /crime-victim crime-victim (?cv-after)
  (bind @nothing ?cv-next)
  (bind (not (substantial ?cv-after)) ?cv-passed)
  (for-each ?cv-man (env-entities [k human])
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
  (open-case ?dc-victim ?dc-victim [k evidence-box] (evidence-room)))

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
; thing a find is kept of. A thing is found where it is picked up: never in a hand or about a man.
(define-func stamp-find (?sf-evidence ?sf-lying)
  (if (and (has-attr ?sf-evidence found-at) (unsubstantial (attr ?sf-evidence found-at)))
      (then
        (set-attr ?sf-evidence found-at (time seconds))
        (bind (found-place ?sf-lying) ?sf-place)
        (if (substantial ?sf-place) (then (set-attr ?sf-evidence found-on ?sf-place))))))

; (file-evidence ?thing ?box) - ?thing is filed in the case's evidence box ?box, out of sight: found now if it is taken
; from where it lies, else let go of by whoever held it, a man who had it stowed about him among them.
(define-func /file-evidence file-evidence (?fe-thing ?fe-box)
  (if (substantial (spatial ?fe-thing gripped-by /env))
      (then (spatial-write ?fe-thing gripped-by @nothing /env))
      (else (stamp-find ?fe-thing ?fe-thing)))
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
  (create-entity [k fingerprint-lift] (spatial ?lp-box space /env)): ?lp-lift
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
  (for-each ?pm-man (env-entities [k human])
    (if (and ?pm-passed (substantial (attr ?pm-man printed-at))) (then (bind ?pm-man ?pm-next) (break)))
    (if (eq ?pm-man ?pm-after) (then (bind @true ?pm-passed))))
  ?pm-next)

; (lift-source ?thing) and (lift-index ?thing) - the thing a lift's print was lifted from and its place among
; that thing's prints; @nothing for anything but a lift.
(define-func /lift-source lift-source (?ls-thing)
  (cond (case (is-a ?ls-thing [k fingerprint-lift]) (attr ?ls-thing lifted-from))
        (else @nothing)))

(define-func /lift-index lift-index (?li-thing)
  (cond (case (is-a ?li-thing [k fingerprint-lift]) (attr ?li-thing print-index))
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
; cause_means.
(define-func /means-fits means-fits (?mf-cause ?mf-thing)
  (bind @false ?mf-fits)
  (for-each-row cause_means [/cause ?mf-row-cause] [/means ?mf-row-means]
    (if (and (is-a ?mf-cause ?mf-row-cause) (means-is ?mf-thing ?mf-row-means))
        (then (bind @true ?mf-fits) (break))))
  ?mf-fits)

; (means-is ?thing ?means) - ?thing is of the kind ?means names, or carries the flag it names.
(define-func means-is (?mi-thing ?mi-means)
  (cond (case (is-kind ?mi-means) (is-a ?mi-thing ?mi-means))
        (else (has-flag ?mi-thing ?mi-means))))

; Where a thing pointed at as it is said sits in its (this <thing> <kind>).
(define-const k-pointed-thing-field 1)

; (told-wrote ?speaker ?msg) - the thing the line ?msg ?speaker said where the player heard it tells him ?speaker
; wrote: his yes to the player's asking whether he wrote it ("did you write this letter?"); @nothing for any other
; line.
(define-func /told-wrote told-wrote (?speaker ?msg)
  (bind (asked-clause ?msg) ?tw-asked)
  (cond (case (not (is-clause ?tw-asked)) @nothing)
        (case (not (and (eq ?tw-asked.subject ?speaker) (eq ?tw-asked.label WRITE))) @nothing)
        (case (neq (head (msg-sentences ?msg)) @true) @nothing)
        (case (matches ?tw-asked.target (this ?..)) (nth k-pointed-thing-field ?tw-asked.target))
        (else ?tw-asked.target)))
