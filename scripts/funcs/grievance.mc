; Per-dimension centered swing: swing * (2v - 1), v the 0..1 reading (raw for
; trait self-beliefs / attrs; clamped for the transient mood dims).
(define-func delib-ctr (?v ?swing)
  (* ?swing (- (* 2.0 ?v) 1.0)))

(define-func delib-ctrc (?v ?swing)
  (* ?swing (- (* 2.0 (clamp ?v 0.0 1.0)) 1.0)))

; How hard this grievance pushes toward one class of outlet, before that outlet's own
; base weight: the grievance's heat, the caller's class multiplier (its aggressive-tilt /
; prosocial-tilt, or 1 for an outlet no disposition steers), and the compounding a held
; rationalisation about the focus adds (its narrative is the target, the focus the aux).
(define-const k-grievance-spent-fraction 0.75)

; (spend-grievance ?act): the act ?act was done on a grievance's behalf and succeeded, so every
; pressure that caused it is released by grievance_spent_fraction of its remaining salience.
(define-func spend-grievance (?act)
  (for-each ?pressure (every {@self pressure ? ?})
    (if (has-cause ?act ?pressure)
        (then (discharge-pressure ?pressure k-grievance-spent-fraction)))))

; (grievance-drive ?pressure ?focus ?tilt) - how hard the grievance ?pressure pushes @self toward an
; outlet against ?focus: how strongly he feels it, his tilt, the justifications he holds against ?focus,
; and the kind of wrong it was.
(define-func grievance-drive (?pressure ?focus ?tilt)
  (* (* (pressure-intensity ?pressure)
        (* ?tilt (+ 1.0 (* k-justify-per (prob {@self justify ? ?focus})))))
     (wrong-severity ?pressure ?focus)))

(define-const k-justify-per 0.1)

; THE KIND OF WRONG: how much more, or less, than an ordinary wrong a grievance over each construed
; kind of act pushes toward doing something about it - harm and coercion more than a theft, a theft
; more than a slight. A grievance whose wrong is none of these weighs as an ordinary one.
(define-table wrong_severity (fields category severity)
  (record [k harm-act]          1.5)
  (record [k coercion-act]      1.5)
  (record [k threaten-act]      1.2)
  (record [k abandonment-act]   1.0)
  (record [k betray-act]        1.0)
  (record [k appropriation-act] 1.0)
  (record [k repudiation-act]   0.8)
  (record [k expose-act]        0.8)
  (record [k degrade-act]       0.7)
  (record [k slight-act]        0.5))

(define-const k-ordinary-wrong-severity 1.0)

; (wrong-severity ?pressure ?focus) - the weight of the gravest kind the act of ?focus's that caused
; ?pressure is construed as; an ordinary wrong's when it caused none.
(define-func wrong-severity (?pressure ?focus)
  (bind (caused-by ?pressure {?focus ? ? /ever}) ?wrong)
  (bind 0.0 ?gravest)
  (if (is-belief ?wrong)
      (then
        (for-each-row wrong_severity [/category ?category] [/severity ?severity]
          (if (construed-as ?wrong ?category) (then (bind (max ?gravest ?severity) ?gravest))))))
  (flip (> ?gravest 0.0) ?gravest k-ordinary-wrong-severity))

; WHO DID IT: what @self holds of the wrongdoer ?focus bends how he answers the wrong. His care for him
; (kin wronging kin) holds him back from reporting him and from striking at him; his dread of him from
; confronting him; a wrongdoer of a class above him sends him to the law rather than at the man. A
; wrong he has already answered once against ?focus - reported, exposed, humiliated, coerced - pushes
; less.
(define-const k-care-restraint 0.75)

(define-const k-dread-restraint 0.8)

(define-const k-class-above-lawful 0.5)

(define-const k-class-above-restraint 0.3)

(define-const k-answered-grievance-share 0.5)

; (lawful-answer ?focus) - how far @self's standing with ?focus moves him to answer a wrong by the law.
(define-func lawful-answer (?focus)
  (* (* (cared-restraint ?focus) (+ 1.0 (* k-class-above-lawful (class-above ?focus))))
     (answered-share ?focus)))

; (own-answer ?focus) - how far @self's standing with ?focus moves him to answer a wrong himself.
(define-func own-answer (?focus)
  (* (* (cared-restraint ?focus) (- 1.0 (* k-dread-restraint (/ (stance-band ?focus [k dread]) 3.0))))
     (* (max 0.0 (- 1.0 (* k-class-above-restraint (class-above ?focus)))) (answered-share ?focus))))

(define-func cared-restraint (?focus)
  (- 1.0 (* k-care-restraint (/ (max 0.0 (stance-band ?focus [k care])) 2.0))))

; (class-above ?focus) - how many classes ?focus stands above @self, 0 when not above or unknown.
(define-func class-above (?focus)
  (bind (class-rank @self) ?own)
  (bind (class-rank ?focus) ?theirs)
  (flip (and (>= ?own 0) (> ?theirs ?own)) (+ /float (- ?theirs ?own) 0) 0.0))

(define-func answered-share (?focus)
  (flip (any {@self report-crime|expose|humiliate|coerce ?focus /succ /ever}) k-answered-grievance-share 1.0))
