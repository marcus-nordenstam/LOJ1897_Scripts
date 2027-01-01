; ----------------------------------------------------------------------------
; standing (reflex) - how @self comes to regard a man he knows by who he IS (funcs/standing.mc):
; everything known of him is felt when @self meets him, and each thing again, within the half-hour,
; when what @self knows of it is born or changes - his conduct, class, fortune, looks and company.
; ----------------------------------------------------------------------------

(reflex {@self acquaintance ?other}:?acquaintance
  (on born)
  (effects (judge-standing ?other ?acquaintance)))

(reflex {?other honesty ?band}:?honesty
  (on born)
  (answer half-hourly)
  (belief (neq ?other @self) {@self acquaintance ?other})
  (effects (feel-conduct ?other honesty ?honesty)))

(reflex {?other piety ?band}:?piety
  (on born)
  (answer half-hourly)
  (belief (neq ?other @self) {@self acquaintance ?other})
  (effects (feel-conduct ?other piety ?piety)))

(reflex {?other sobriety ?band}:?sobriety
  (on born)
  (answer half-hourly)
  (belief (neq ?other @self) {@self acquaintance ?other})
  (effects (feel-conduct ?other sobriety ?sobriety)))

(reflex {?other class-situation ?class}:?class-situation
  (on born)
  (answer half-hourly)
  (belief (neq ?other @self) {@self acquaintance ?other})
  (effects (feel-class ?other ?class-situation)))

(reflex {?other wealth ?}:?wealth
  (on born)
  (answer half-hourly)
  (belief (neq ?other @self) {@self acquaintance ?other})
  (effects (feel-fortune ?other ?wealth)))

(reflex {?other prestige ?}:?prestige
  (on born)
  (answer half-hourly)
  (belief (neq ?other @self) {@self acquaintance ?other})
  (effects
    (feel-fortune ?other ?prestige)
    (feel-attraction ?other ?prestige)))

(reflex {?other attractiveness ?}:?attractiveness
  (on born)
  (answer half-hourly)
  (belief (neq ?other @self) {@self acquaintance ?other})
  (effects (feel-attraction ?other ?attractiveness)))

(reflex {?other friend ?companion}:?friend
  (on born)
  (answer half-hourly)
  (belief (neq ?other @self) (neq ?companion @self)
          {@self acquaintance ?other})
  (effects (feel-company ?other ?companion ?friend)))

; What a man's standing is felt as, per unit of its pull: one judgment lands a feeling about where
; a lifetime of nightly judging under the old decay settled.
(define-const k-standing-felt-scale 3.0)

(define-const k-attraction-felt-scale 8.0)

(define-const k-caring-base 0.4)

(define-const k-class-match-warmth 0.08)

(define-const k-class-mismatch-warmth 0.20)

(define-const k-envy-esteem 0.30)

(define-const k-envy-gap-min 0.15)

(define-const k-transitive-warmth 0.25)

(define-const k-adult-age 16.0)

(define-const k-age-gap-penalty 0.50)

(define-const k-standing-envy-weight 0.6)

(define-const k-standing-envy-hours 96.0)

(define-const k-longing-weight 0.6)

(define-const k-longing-hours 96.0)

; ?who's age in years when his birth date is known, else -1.0.
(define-func (known-age ?who)
  (flip (any {?who birth-date ?}): ?born (floor (age ?born.target)) -1.0))

; The mean upward gap between ?other's prestige and wealth and @self's, over the ones known of both.
(define-func (fortune-gap ?other)
  (any /most-substantial {?other prestige ?their-prestige=-1.0})
  (any /most-substantial {@self prestige ?my-prestige=-1.0})
  (any /most-substantial {?other wealth ?their-wealth=-1.0})
  (any /most-substantial {@self wealth ?my-wealth=-1.0})
  (bind ?np (flip (and (>= ?their-prestige 0.0) (>= ?my-prestige 0.0)) 1.0 0.0))
  (bind ?nw (flip (and (>= ?their-wealth 0.0) (>= ?my-wealth 0.0)) 1.0 0.0))
  (flip (> (+ ?np ?nw) 0.0)
        (/ (+ (* ?np (- ?their-prestige ?my-prestige)) (* ?nw (- ?their-wealth ?my-wealth)))
           (+ ?np ?nw))
        0.0))

; Envy of ?other's fortune, over what @self knows of it.
(define-func (feel-envy ?other ?gap)
  (cond (case (any {?other prestige ?}): ?fortune
          (feel envy ?other (* k-standing-envy-weight ?gap) @false k-standing-envy-hours @nothing ?fortune @nothing))
        (case (any {?other wealth ?}): ?riches
          (feel envy ?other (* k-standing-envy-weight ?gap) @false k-standing-envy-hours @nothing ?riches @nothing))))

; His conduct on ?dim against @self's own standard, felt on esteem, warmth and trust.
(define-func (feel-conduct ?other ?dim ?cause)
  (band-virtue ?other ?dim @nothing): ?theirs
  (if (and (substantial ?theirs)
           (table-match conduct-stance dim ?dim esteem ?we warmth ?ww trust ?wt))
      (then
        (bind ?caring (+ k-caring-base (band-virtue @self ?dim 0.5)))
        (bind ?pull (* k-standing-felt-scale (* ?caring (* (- ?theirs 0.5) 2.0))))
        (feel-stance ?other esteem (* ?we ?pull) ?cause)
        (feel-stance ?other warmth (* ?ww ?pull) ?cause)
        (feel-stance ?other trust (* ?wt ?pull) ?cause))))

; His class against @self's, felt on warmth.
(define-func (feel-class ?other ?cause)
  (any /most-substantial {@self class-situation ?my-class=@nothing})
  (any /most-substantial {?other class-situation ?their-class=@nothing})
  (if (and (substantial ?my-class) (substantial ?their-class))
      (then (feel-stance ?other warmth
                         (* k-standing-felt-scale
                            (flip (= ?my-class ?their-class)
                                  k-class-match-warmth
                                  (- 0.0 k-class-mismatch-warmth)))
                         ?cause))))

; A fortune above @self's own, felt as envy and on esteem.
(define-func (feel-fortune ?other ?cause)
  (bind ?gap (fortune-gap ?other))
  (if (> ?gap k-envy-gap-min)
      (then
        (feel-stance ?other esteem (* k-standing-felt-scale (- 0.0 (* k-envy-esteem ?gap))) ?cause)
        (feel-envy ?other ?gap))))

; The company he keeps: his friendship with a man @self dislikes, felt on warmth.
(define-func (feel-company ?other ?companion ?cause)
  (bind ?ill (min (stance ?companion warmth) 0.0))
  (if (< ?ill 0.0)
      (then (feel-stance ?other warmth (* k-standing-felt-scale (* k-transitive-warmth ?ill)) ?cause))))

; Does @self's orientation draw him to ?other's sex? An unknown orientation reads as the common one.
(define-func (drawn-to ?same-sex)
  (any /most-substantial {@self sexual-orient ?orient=@nothing})
  (bind ?orient (flip (substantial ?orient) ?orient hetero))
  (flip (table-match orientation-draw orient ?orient same-sex ?same opposite-sex ?opposite)
        (= (flip ?same-sex ?same ?opposite) 1)
        @false))

(define-func (feel-attraction ?other ?cause)
  (bind ?born-in (birth-family-of @self))
  (any /most-substantial {@self gender ?my-sex=@nothing})
  (any /most-substantial {?other gender ?their-sex=@nothing})
  (any /most-substantial {@self age ?age=-1})
  (bind ?my-age (+ /float ?age 0))
  (bind ?their-age (known-age ?other))
  (if (and (substantial ?my-sex) (substantial ?their-sex)
           (drawn-to (= ?my-sex ?their-sex))
           -{@self parent|child|stepparent|stepchild ?other}
           (or (unsubstantial ?born-in) (neq ?born-in (birth-family-of ?other)))
           (or (< ?my-age 0.0) (>= ?my-age k-adult-age))
           (or (< ?their-age 0.0) (>= ?their-age k-adult-age))
           (table-match mate-value-weights gender ?my-sex looks ?w-looks status ?w-status))
      (then
        (any /most-substantial {?other attractiveness ?their-looks=-1.0})
        (any /most-substantial {?other prestige ?their-prestige=-1.0})
        (bind ?value (+ (* ?w-looks (max ?their-looks 0.0))
                        (* ?w-status (max ?their-prestige 0.0))))
        (if (and (>= ?my-age 0.0) (>= ?their-age 0.0))
            (then (bind ?value (- ?value (* k-age-gap-penalty (/ (difference ?my-age ?their-age) 10.0))))))
        (if (> ?value 0.0)
            (then
              (feel-stance ?other attraction (* ?value k-attraction-felt-scale) ?cause)
              (cond (case (any {?other attractiveness ?}): ?looks
                      (feel longing ?other (* k-longing-weight ?value) @false k-longing-hours @nothing ?looks @nothing))
                    (case (any {?other prestige ?}): ?standing
                      (feel longing ?other (* k-longing-weight ?value) @false k-longing-hours @nothing ?standing @nothing))))))))

; Everything @self knows of him, felt at once: what meeting him is.
(define-func (judge-standing ?other ?cause)
  (for-each-row conduct-stance /(dim ?dim)
    (feel-conduct ?other ?dim ?cause))
  (feel-class ?other ?cause)
  (feel-fortune ?other ?cause)
  (for-each-distinct ?companion {?other friend ?companion}
    (feel-company ?other ?companion ?cause))
  (feel-attraction ?other ?cause))
