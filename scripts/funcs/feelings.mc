; ----------------------------------------------------------------------------
; feelings - how a feeling arises: how strongly it is felt when it is minted, and the mint.
;
; A feeling {@self emotion <kind> <focus>} is felt at a STRENGTH (0..1): the weight of what
; happened, bent at its onset by the traits that bend feelings of its kind and by how agitated he
; already is. Its COURSE is held, kept while its situation is open and moved only by what happens
; (a closer, a habituation over its span), or passing, fading over its span as an episode. A
; reminder stirs it for minutes above that (stir-feeling). Felt now is emotion-intensity; the level
; without the stir is emotion-strength. Every feeling settles the mood it is felt into.
; ----------------------------------------------------------------------------


; How a trait bends a feeling of this kind, felt over an act of this construed category (`_` =
; over anything): its strength becomes strength x (1 + gain x lean) + offset x lean, the lean being
; trait - 0.5, or only its excess above the mean on a one-sided row (the dark tetrad: low sadism
; is ordinary aversion, not a bonus). A negative gain dampens; an offset can raise a feeling from
; nothing or drive one to nothing - the sadist's relish where others feel contempt. Psychopathy
; takes guilt at its onset: whole at the mean, half at 0.7, nothing from 0.9.
(define-table trait_affect (fields trait kind category gain offset one-sided)
  (record volatility  [k anger]              _           0.8 0.0    0)
  (record volatility  [k fear]               _           0.8 0.0    0)
  (record volatility  [k distress]           _           0.8 0.0    0)
  (record volatility  [k surprise]           _           0.8 0.0    0)
  (record volatility  [k jealousy]           _           0.8 0.0    0)
  (record withdrawal  [k grief]              _           0.8 0.0    0)
  (record withdrawal  [k fear]               _           0.8 0.0    0)
  (record withdrawal  [k shame]              _           0.8 0.0    0)
  (record withdrawal  [k guilt]              _           0.8 0.0    0)
  (record withdrawal  [k anxiety]            _           0.8 0.0    0)
  (record enthusiasm  [k joy]                _           0.6 0.0    0)
  (record enthusiasm  [k hope]               _           0.6 0.0    0)
  (record enthusiasm  [k pride]              _           0.6 0.0    0)
  (record enthusiasm  [k gratitude]          _           0.6 0.0    0)
  (record enthusiasm  [k affection]          _           0.6 0.0    0)
  (record enthusiasm  [k relief]             _           0.6 0.0    0)
  (record narcissism  [k humiliation]        _           1.2 0.0    1)
  (record narcissism  [k shame]              _           1.2 0.0    1)
  (record narcissism  [k anger]              _           1.2 0.0    1)
  (record narcissism  [k contempt]           _           1.2 0.0    1)
  (record narcissism  [k envy]               _           1.2 0.0    1)
  (record psychopathy [k guilt]              _          -2.5 0.0    1)
  (record psychopathy [k fear]               _          -0.6 0.0    1)
  (record psychopathy [k anxiety]            _          -2.0 0.0    1)
  (record psychopathy [k surprise]           _          -0.6 0.0    1)
  (record psychopathy [k distress]           _          -0.6 0.0    1)
  (record compassion  [k sympathy]           _           1.2 0.0    0)
  (record sadism      [k contempt]           betray-act  0.0 -2.0   1)
  (record sadism      [k joy]                betray-act  0.0 1.0    1)
  (record sadism      [k pride]              betray-act  0.0 1.2    1)
  ; Tastes: how a trait bends meeting a particular (category taste, funcs/particulars.mc).
  (record psychopathy [k porter]             taste       0.0 0.8    1)
  (record sadism      [k porter]             taste       0.0 0.6    1)
  (record psychopathy [k coffee]             taste       0.0 0.6    1)
  (record industriousness [k gin]            taste       0.0 -1.0   0)
  (record enthusiasm  [k gin]                taste       0.0 0.6    0)
  (record devoutness  [k gin]                taste       0.0 -1.2   0)
  (record industriousness [k whisky]         taste       0.0 -0.8   0)
  (record enthusiasm  [k whisky]             taste       0.0 0.6    0)
  (record devoutness  [k whisky]             taste       0.0 -1.2   0)
  (record devoutness  [k beer]               taste       0.0 -0.8   0)
  (record devoutness  [k porter]             taste       0.0 -0.8   0)
  (record devoutness  [k claret]             taste       0.0 -0.6   0)
  (record devoutness  [k tea-drink]          taste       0.0 0.6    0)
  (record devoutness  [k lemonade]           taste       0.0 1.0    0)
  (record devoutness  [k sermon-book]        taste       0.0 1.2    0)
  (record politeness  [k romance-novel]      taste       0.0 0.6    0)
  (record compassion  [k romance-novel]      taste       0.0 0.6    0)
  (record assertiveness [k adventure-novel]  taste       0.0 0.8    0)
  (record compassion  [k adventure-novel]    taste       0.0 -0.6   0)
  (record intellect   [k detective-novel]    taste       0.0 0.6    0)
  (record intellect   [k scientific-romance] taste       0.0 0.8    0)
  (record openness    [k scientific-romance] taste       0.0 0.8    0)
  (record volatility  [k penny-dreadful]     taste       0.0 0.8    0)
  (record intellect   [k poetry-book]        taste       0.0 0.6    0)
  (record openness    [k poetry-book]        taste       0.0 1.0    0)
  (record orderliness [k almanac]            taste       0.0 0.8    0)
  (record openness    [k roast-beef]         taste       0.0 -0.6   0)
  (record openness    [k mutton]             taste       0.0 -0.6   0)
  (record openness    [k bread]              taste       0.0 -0.4   0)
  (record openness    [k curry]              taste       0.0 0.8    0)
  (record openness    [k pickles]            taste       0.0 0.8    0)
  (record politeness  [k pudding]            taste       0.0 0.5    0)
  (record compassion  [k pudding]            taste       0.0 0.5    0)
  (record volatility  [k pie]                taste       0.0 0.5    0)
  (record volatility  [k pudding]            taste       0.0 0.5    0))

; One trait_affect row applied to ?felt by a trait at ?value.
(define-func trait-felt (?felt ?gain ?offset ?one-sided ?value)
  (bind (flip (= ?one-sided 1) (max (- ?value 0.5) 0.0) (- ?value 0.5)) ?lean)
  (+ (* ?felt (+ 1.0 (* ?gain ?lean))) (* ?offset ?lean)))

; ?felt bent by every trait_affect row for ?kind and ?category, by the trait @self holds.
(define-func trait-bent (?kind ?category ?felt)
  (for-each-row trait_affect [/trait ?trait] [/kind ?row-kind] [/category ?row-category]
                             [/gain ?gain] [/offset ?offset] [/one-sided ?one-sided]
    (if (and (= ?row-kind ?kind) (trait-row-covers ?row-category ?category))
        (then (bind (trait-felt ?felt ?gain ?offset ?one-sided (held-trait ?trait)) ?felt))))
  ?felt)

; (held-trait ?trait) - the value @self holds of the trait ?trait, the mean when he holds none.
(define-func held-trait (?trait)
  (any {@self ?trait ?value=0.5})
  ?value)

; Does a trait_affect row of ?row-category cover a feeling over ?category.
(define-func trait-row-covers (?row-category ?category)
  (flip (substantial ?row-category)
        (flip (substantial ?category) (= ?row-category ?category) @false)
        @true))

; The strength a feeling of ?kind over an act of ?category (@nothing = none named) is felt with at
; its onset, from the weight of what happened: bent by every trait_affect row for the kind and the
; category, then by how far his agitation stands from calm.
(define-func onset-strength (?kind ?weight ?category)
  (any {@self agitation ?agitation=0.5})
  (bind (trait-bent ?kind ?category (+ /float ?weight 0.0)) ?felt)
  (clamp (* ?felt (+ 1.0 (* (- (clamp ?agitation 0.0 1.0) 0.5) k-agitation-onset-gain))) 0.0 1.0))

; (feel ?kind ?focus ?weight ?held ?span ?category ?cause ?through) - @self feels ?kind about ?focus
; over ?cause (a belief; @nothing is the act the reflex dispatching it construes), from an event of
; weight ?weight over an act of ?category (@nothing = none named): held while its situation is open
; (?held @true) or passing, over ?span hours (0: a held feeling that never habituates). ?through, a
; belief or @nothing, is the standing disposition it was felt through, a second cause. Too faint to
; be felt, it is not minted.
(define-func feel (?kind ?focus ?weight ?held ?span ?category ?cause ?through)
  (bind (onset-strength ?kind ?weight ?category) ?strength)
  (if (>= ?strength k-felt-floor)
      (then
        (if (substantial ?through)
            (then (mint-feeling ?kind ?focus ?strength ?held ?span ?cause ?through))
            (else (mint-feeling ?kind ?focus ?strength ?held ?span ?cause)))
        (settle-mood))))

; (felt-most ?kind) - how strongly @self feels ?kind now, the strongest of his feelings of that kind;
; 0 when he feels none.
(define-func felt-most (?kind)
  (bind 0.0 ?most)
  (for-each ?feeling (every {@self emotion ?kind ?})
    (bind (max ?most (emotion-intensity ?feeling)) ?most))
  ?most)

; The faintest strength a feeling is felt at; below it, nothing is felt, and a feeling moved below it
; is gone.
(define-const k-felt-floor 0.05)

(define-const k-agitation-onset-gain 0.5)

; A duty lapsed - a missed service, an occasion, a burial overdue - is a light guilt that passes: no
; deed a man carries for years.
(define-const k-lapsed-duty-weight 0.3)

(define-const k-lapsed-duty-hours 72.0)

; How long a reminder's stir runs before it falls back, and how far it lifts a feeling toward its
; full height over its level.
(define-const k-stir-minutes 20.0)

(define-const k-stir-share 0.5)

; (stir-about ?about) - a reminder of ?about (the deed or the man named, asked about, met) stirs every
; feeling @self holds about it, or about a deed of his: each lifted toward its full height by
; k-stir-share of what its level leaves, for k-stir-minutes.
(define-func stir-about (?about)
  (bind @false ?stirred)
  (for-each ?feeling (every {@self emotion ? ?})
    (bind ?feeling.auxiliary ?focus)
    (if (or (and (is-object ?focus) (is-object ?about) (eq ?focus ?about))
            (and (is-belief ?focus) (is-belief ?about) (eq ?focus ?about))
            (and (is-belief ?focus) (is-object ?about)
                 (or (and (is-object ?focus.subject) (eq ?focus.subject ?about))
                     (and (is-object ?focus.target) (eq ?focus.target ?about)))))
        (then
          (bind (emotion-strength ?feeling) ?level)
          (if (and (>= ?level k-felt-floor)
                   (stir-feeling ?feeling (* ?level k-stir-share) k-stir-minutes))
              (then (bind @true ?stirred))))))
  (if ?stirred (then (settle-mood))))

; (move-feeling ?feeling ?factor) - what happened moves the feeling ?feeling: its strength scaled by
; ?factor. Moved below k-felt-floor, it is gone.
(define-func move-feeling (?feeling ?factor)
  (step-feeling ?feeling ?factor)
  (if (< (emotion-strength ?feeling) k-felt-floor) (then (end-belief ?feeling)))
  (settle-mood))

; (step-feelings-causing ?act ?factor) - every feeling @self holds that caused ?act is moved by ?factor:
; what was done on its behalf moves it.
(define-func step-feelings-causing (?act ?factor)
  (for-each ?feeling (every {@self emotion ? ?})
    (if (has-cause ?act ?feeling) (then (move-feeling ?feeling ?factor)))))

; (close-feelings-caused-by ?cause) - every feeling @self holds over ?cause ends: its situation is
; closed.
(define-func close-feelings-caused-by (?cause)
  (end-where ?feeling {@self emotion ? ?} (has-cause ?feeling ?cause))
  (settle-mood))
