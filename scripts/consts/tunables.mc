; ----------------------------------------------------------------------------
; tunables.mc - shared tunable constants.
; ----------------------------------------------------------------------------


; The monthly base rate a LAWFUL grievance outlet (confess / report) rolls at, before
; its own base weight and the actor's drive. The unlawful outlets use (crime-scale)
; instead - this is its lawful twin, kept at the same magnitude so a lawful and an
; unlawful response to the same grievance stay comparable.
(define-const k-grievance-rate 0.1)

; Grievance tilt swings: how far one dimension at 0 or 1 moves its category
; multiplier off the 1.0 baseline. Trait is dispositional (larger), mood transient
; (smaller); each held rationalisation adds k-justify-per to the (1 + discount) wrap.
(define-const k-trait-swing 0.2)
(define-const k-mood-swing 0.15)

(define-const k-drive-trait-swing 0.6)

(define-const k-founder-age-min 20)
(define-const k-founder-age-max 49)

; A destination with no place to walk to - a kind, a thing known nowhere - is a day's errand.
(define-const k-default-errand-min 480.0)

; The crimes of one kind classify-life-aim weighs against piety: past 0.05 + 4 x 0.25 its discount is
; whole, so a fifth changes nothing.
(define-const k-piety-crimes-weighed 4)

(define-const k-run-delib-turn-rate 12.0)
; OPEN / CLOSE: how long a door swings or a drawer slides, from shut to fully open.
(define-const k-open-seconds 1.0)

; The household cook's public-bb claim lifetime, in sim seconds: how long a posted claim
; keeps the rest of the household from claiming the kitchen.

(define-const k-talks-lately-seconds 3600.0)

; How far a voice carries, through walls or not: spoken, and called out - a hail, and the
; answers to one. The [k speech] and [k shout] sounds' radii (bounds/sounds.mc).
(define-const k-speech-earshot 8.0)
(define-const k-shouting-distance 10.0)

(define-const k-talk-spot-far-m 3.0)
