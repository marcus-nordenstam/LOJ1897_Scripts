; The leisure drives advance with the body at each charge, by the minutes his own acts spent in each
; (construed-act ..) category since the last one (construed-minutes).


(define-func sociability (?enthusiasm ?withdrawal)
  (clamp (- (+ 1.0 (delib-ctr ?enthusiasm k-drive-trait-swing))
            (delib-ctr ?withdrawal k-drive-trait-swing))
         0.0 k-sociability-max))

(define-func emit-leisure-bands (?strain ?tedium ?social-hunger)
  (mint-band {@self ease} ?strain [k frayed] k-frayed-min [k strained] k-strained-min [k at-ease] -1)
  (mint-band {@self stimulation} ?tedium [k restless] k-restless-min [k bored] k-bored-min [k engaged] -1)
  (mint-band {@self company} ?social-hunger [k isolated] k-isolated-min [k lonely] k-lonely-min
             [k companionable] (flip {@self company [k crowded]} k-companionable-recovered-min k-companionable-min)
             [k crowded] -2))

; A night's sleep takes most of his crowding away: an introvert wakes still carrying more of it.
(define-func /sleep restore-company ()
  (attr @self social-hunger): ?was
  (clamp (* k-sleep-crowding-kept
            (- k-sociability-max (sociability (attr @self enthusiasm) (attr @self withdrawal))))
         0.0 1.0): ?kept
  (flip (< ?was 0.0) (* ?was ?kept) ?was): ?rested
  (set-attr @self social-hunger ?rested)
  (emit-leisure-bands (attr @self strain) (attr @self tedium) ?rested))

(define-const k-strained-min 0.4)

(define-const k-frayed-min 0.75)

(define-const k-bored-min 0.5)

(define-const k-restless-min 0.8)

(define-const k-lonely-min 0.45)

(define-const k-isolated-min 0.8)

(define-const k-companionable-min -0.5)

; Crowded stays until he has recovered this far: a few minutes alone do not undo it.
(define-const k-companionable-recovered-min -0.2)

; The share of his crowding an average man still carries after a night's sleep; an introvert keeps
; more of it, an extravert less (times (sociability-max - sociability)).
(define-const k-sleep-crowding-kept 0.3)

; The most sociable a man can be: what his company wears and his solitude recovers scale by.
(define-const k-sociability-max 2.0)
