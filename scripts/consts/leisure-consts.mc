; ----------------------------------------------------------------------------
; leisure-consts.mc - the rates and band thresholds of the three leisure drives
; (funcs/leisure-drives.mc), per waking hour unless named otherwise.
; ----------------------------------------------------------------------------

; STRAIN, 0 fresh .. 1 worn out: a day's toil strains an average man by the afternoon and frays him
; by a long evening's end; an hour at rest takes off what two hours of toil put on.
(define-const k-strain-toil-per-hour 0.08)
(define-const k-strain-rest-per-hour 0.15)
(define-const k-strain-ease-per-hour 0.08)
(define-const k-strain-stress-gain 1.0)
(define-const k-strained-min 0.4)
(define-const k-frayed-min 0.75)

; TEDIUM, 0 engaged .. 1 restless: a waking day with nothing new in it bores him by the evening.
(define-const k-tedium-per-waking-hour 0.05)
(define-const k-tedium-play-relief-per-hour 0.3)
(define-const k-tedium-social-relief-per-hour 0.1)
(define-const k-tedium-devotion-relief-per-hour 0.05)
(define-const k-tedium-sleep-relief-per-hour 0.1)
(define-const k-bored-min 0.5)
(define-const k-restless-min 0.8)

; SOCIAL-HUNGER, -1 crowded .. 1 isolated: a waking day without a word with anyone leaves an
; average man lonely; an hour's talk with a friend satisfies a day's hunger, and below zero each
; social hour wears him toward crowded.
(define-const k-social-hunger-per-waking-hour 0.03)
(define-const k-social-relief-per-hour 0.5)
(define-const k-solitude-recovery-per-hour 0.25)
(define-const k-lonely-min 0.45)
(define-const k-isolated-min 0.8)
(define-const k-companionable-min -0.5)
; Crowded stays until he has recovered this far: a few minutes alone do not undo it.
(define-const k-companionable-recovered-min -0.2)
; The share of his crowding an average man still carries after a night's sleep; an introvert keeps
; more of it, an extravert less (times (sociability-max - sociability)).
(define-const k-sleep-crowding-kept 0.3)

; A trait's swing on a drive's rate, and the bounds every rate multiplier is clamped to.
(define-const k-leisure-trait-swing 0.5)
(define-const k-leisure-rate-mult-min 0.25)
(define-const k-leisure-rate-mult-max 2.0)

; The most sociable a man can be: what his company wears and his solitude recovers scale by.
(define-const k-sociability-max 2.0)

; What resting bids within the want band, strained and frayed.
(define-const k-strained-rest-value 250.0)
(define-const k-frayed-rest-value 450.0)
