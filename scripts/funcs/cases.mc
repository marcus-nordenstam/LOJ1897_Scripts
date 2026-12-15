; ----------------------------------------------------------------------------
; The law's cases (open-case, rules/tasks/report-crime-task.mc): each kept with its evidence box in
; the evidence room.
; ----------------------------------------------------------------------------

; (evidence-room) - where the law keeps its evidence boxes: until a level has an evidence room, a room
; of its first pub.
(define-func evidence-room ()
  (bind @nothing ?evr-room)
  (for-each ?evr-part (spatial (head (env-entities [k pub-building])) rooms /env)
    (if (is-a ?evr-part [k room]) (then (bind ?evr-part ?evr-room))))
  ?evr-room)

; (open-report-case ?focus) - a report of the crime ?focus names is made, and with a player in the
; world the law opens its case.
(define-func /inline open-report-case (?focus)
  (if (substantial (the-player))
      (then (open-case ?focus [k evidence-box] (evidence-room)))))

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

; (file-evidence ?thing ?box) - ?thing is found and filed in the case's evidence box ?box.
(define-func /file-evidence file-evidence (?fe-thing ?fe-box)
  (stamp-find ?fe-thing ?fe-thing)
  (spatial-write ?fe-thing in-stack ?fe-box /env)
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
