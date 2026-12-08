; ----------------------------------------------------------------------------
; physiology-consts.mc - the tunable rates + band thresholds the physiology
; action (physiology-action.mc) advances each act completion. All content: the
; engine only triggers the action and supplies the elapsed minutes + a recovers
; flag; the model itself lives here.
; ----------------------------------------------------------------------------

(define-const k-fatigue-max 2.0)

; INTOXICATION: what he has drunk and not yet cleared - one alcoholic drink adds its share -
; cleared at a constant rate (about two thirds of a drink an hour). Past staggering he staggers.
(define-const k-intoxication-per-drink 0.11)
(define-const k-staggering-intoxication 0.4)

; PAIN: a blow's sting fades toward the ache of his unhealed wounds with this half-life, and within
; the margin of the ache it is the ache.
(define-const k-pain-sting-half-life-min 30.0)
; The least pain that wakes a sleeper (rouse-reflex.mc): every wound's ache stays under it (wounds.mc).
(define-const k-rousing-pain 0.1)

; THE BODY CLOCK: a pressure toward sleep in fatigue units, read on the PERSONAL clock (the
; world hour minus the man's chronotype). It holds +amp through the night and -amp through the
; day, ramping across midnight and across the morning hour, so a late night or a lie-in pulls
; the next bedtime and waking back toward the clock instead of carrying them forward. The same
; night holds his appetite down, so each man breakfasts on his own morning.
(define-const k-minutes-per-hour 60.0)
