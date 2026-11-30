; ----------------------------------------------------------------------------
; physiology-consts.mc - the tunable rates + band thresholds the physiology
; action (physiology-action.mc) advances each act completion. All content: the
; engine only triggers the action and supplies the elapsed minutes + a recovers
; flag; the model itself lives here.
; ----------------------------------------------------------------------------

; A hungry man wants his meal as a need, a famished one as a crisis.
(define-macro meal-utility-band () (flip (any {@self satiety [k famished]}) crisis need))

; How much more pressing each hour he has been hungry makes what he wants for his meal.
(define-const k-hunger-urgency-per-hour 0.5)

; ADRENALINE: a full surge fades over ~1h of non-fight acts (decay per hour).
(define-const k-adrenaline-decay-per-hour 1.0)
(define-const k-adrenaline-max 1.0)

; FATIGUE: a SLEEP act recovers it (6h clears a full 1.0); any other act accrues
; waking fatigue (~1.0 over a 16h day).
(define-const k-fatigue-recover-per-hour 0.16666667)
(define-const k-fatigue-accrue-per-hour 0.0625)
(define-const k-fatigue-max 2.0)

; INTOXICATION: what he has drunk and not yet cleared - one alcoholic drink adds its share -
; cleared at a constant rate (about two thirds of a drink an hour). Past staggering he staggers.
(define-const k-intoxication-per-drink 0.11)
(define-const k-intoxication-clear-per-hour 0.08)
(define-const k-staggering-intoxication 0.4)

; PAIN: a blow's sting fades toward the ache of his unhealed wounds with this half-life, and within
; the margin of the ache it is the ache.
(define-const k-pain-sting-half-life-min 30.0)
(define-const k-pain-settled-margin 0.005)
; The least pain that wakes a sleeper (rouse.mc): every wound's ache stays under it (wounds.mc).
(define-const k-rousing-pain 0.1)

; THE BODY CLOCK: a pressure toward sleep in fatigue units, read on the PERSONAL clock (the
; world hour minus the man's chronotype). It holds +amp through the night and -amp through the
; day, ramping across midnight and across the morning hour, so a late night or a lie-in pulls
; the next bedtime and waking back toward the clock instead of carrying them forward. The same
; night holds his appetite down, so each man breakfasts on his own morning.
(define-const k-minutes-per-hour 60.0)
(define-const k-hours-per-day 24.0)
(define-const k-circadian-amp 0.25)
(define-const k-circadian-ramp-hours 1.0)
(define-const k-circadian-morning-hour 6.0)
(define-const k-chronotype-sigma-hours 0.5)
(define-const k-chronotype-max-hours 1.0)

; SLEEP: a man goes to bed once his alertness band turns tired, and urgently once it turns
; sleepy; an unslept debt turns it in the day, and that is a nap. A sleep ends once the debt
; left and the body clock together no longer press, never before the inertia floor.
(define-const k-sleep-inertia-min 120.0)
; The hour a man who lives by night wakes at when a window finds him off his shift.
(define-const k-night-waking-hour 12.0)
(define-const k-body-clock-step-min 10.0)
(define-const k-body-clock-search-steps 144.0)

; HUNGER: every act accrues it, sleep included - you wake hungry. Meal acts
; reduce it content-side (set-attr @self hunger ...).
(define-const k-hunger-accrue-per-hour 0.0625)
(define-const k-hunger-max 2.0)
; A served portion is one meal of bites: each bite takes a bite's minutes and relieves its share
; of the hunger a meal relieves (half a hunger in all).
(define-const k-bite-relief 0.16666667)
(define-const k-serving-bites 3)
(define-const k-bite-minutes 10)
; The fast from supper to waking a window's morning finds him at.
(define-const k-overnight-fast-hours 10.0)

; THE BANDS the mind knows its body by - run_physiology mints them from the ADRENALINE-MASKED
; drives, and no rule reads the drives themselves. Alertness over sleepiness: < tired_min alert,
; < sleepy_min tired, else sleepy. Satiety over appetite: < hungry_min sated, < famished_min
; hungry, else famished. Tired is set past the day's debt plus the body clock's evening ramp, so a
; man rested at 06:00 turns tired between 22:10 and 22:40 by his chronotype and sleeps until his
; morning (05:00 - 07:00); set it under the evening and a day's debt alone turns him tired at
; dusk, into a nap the day-phase clock ends three hours later.
(define-const k-sleepy-min 1.0)
(define-const k-tired-min 0.75)
(define-const k-famished-min 1.1)
(define-const k-hungry-min 0.5)
