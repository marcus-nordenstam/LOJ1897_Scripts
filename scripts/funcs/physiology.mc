; ----------------------------------------------------------------------------
; run-physiology (define-func) - the bodily-drive advance, authored as content.
;
; The engine calls it on a body at each hourly charge, with ?duration = the minutes since his last
; charge and ?act = the label of the oblivious act holding him (SLEEP), unassigned when none does;
; with 0 minutes when his mind is brought up; and for an act a window's close cut off, with its
; label and the minutes it ran. What his conscious acts were over the span the leisure drives read
; from (construed-minutes ..).
;
; The drives (the ONE seam where the body advances):
;  - ADRENALINE decays toward 0 over ~1h of non-fight acts (the fight / flee /
;    scream acts pump it to 1 content-side). It MASKS the felt drives: the raw
;    fatigue / hunger DEBTS keep accruing, but sleepiness / appetite = debt*mask,
;    so a combatant reads calm until the surge fades - then the debt lands at
;    once (the post-fight crash).
;  - FATIGUE: a SLEEP act recovers it, any other act accrues the day's fatigue.
;    Sleepiness = mask * (fatigue + the body clock's pressure) drives the sleep pull.
;  - HUNGER: every act accrues it, sleep included (you rise hungry). Meal acts
;    reduce it content-side. Appetite = mask * hunger, held down through his night,
;    gates the meal aspect.
;
; ATTRS and the BANDS the mind knows them by. The engine charges every body hourly, asleep or conscious.
; The drives are imperceptible scalars: the mind holds only {@self alertness <band>}
; and {@self satiety <band>}, minted here with the band dead-band, so a belief is written only
; when a drive crosses a threshold.
; ----------------------------------------------------------------------------


; The hour of the instant ?t on @self's own clock, 0 .. 24.
(define-func circadian-hour (?t)
  (modulo (- (+ /float (hour ?t) (/ /float (minute ?t) k-minutes-per-hour)) (attr @self chronotype))
          k-hours-per-day))

; The body clock's pressure toward sleep at the instant ?t: +amp at night, -amp by day,
; ramping across his midnight and his morning hour.
(define-func circadian-pressure (?t)
  (circadian-hour ?t): ?u
  (cond (case (< ?u k-circadian-ramp-hours)
              (* k-circadian-amp (/ ?u k-circadian-ramp-hours)))
        (case (< ?u (- k-circadian-morning-hour k-circadian-ramp-hours))
              k-circadian-amp)
        (case (< ?u (+ k-circadian-morning-hour k-circadian-ramp-hours))
              (* k-circadian-amp (/ (- k-circadian-morning-hour ?u) k-circadian-ramp-hours)))
        (case (< ?u (- k-hours-per-day k-circadian-ramp-hours))
              (- 0.0 k-circadian-amp))
        (else (* k-circadian-amp (/ (- ?u k-hours-per-day) k-circadian-ramp-hours)))))

(define-func emit-body-bands (?sleepiness ?appetite)
  (mint-band {@self alertness} ?sleepiness sleepy k-sleepy-min tired k-tired-min alert -1)
  (mint-band {@self satiety} ?appetite famished k-famished-min hungry k-hungry-min sated -1))

; The band a drive ?v stands in - 0 below ?low, 1 below ?high, 2 above - as mint-band settles
; it: within the dead band of a threshold it keeps the band ?was.
(define-func drive-band (?v ?low ?high ?was)
  (bind (band-dead-band) ?dead)
  (cond (case (>= ?v (+ ?high ?dead)) 2)
        (case (and (>= ?v (+ ?low ?dead)) (< ?v (- ?high ?dead))) 1)
        (case (< ?v (- ?low ?dead)) 0)
        (else ?was)))

; How long a conscious act begun now may run before his body crosses a band he knows it by -
; alertness or satiety - stepped forward through the same drives run-physiology advances, from
; the body as last charged plus the ?uncharged minutes since. ?max when nothing crosses within
; it. The engine cuts an act longer than an hour to this, so he decides again as it changes.
(define-func /body-horizon body-horizon (?uncharged ?max)
  (bind (attr @self fatigue) ?fatigue)
  (bind (attr @self hunger) ?hunger)
  (bind (attr @self adrenaline) ?adrenaline)
  (bind (drive-band (attr @self sleepiness) k-tired-min k-sleepy-min 0) ?alertness-was)
  (bind (drive-band (attr @self appetite) k-hungry-min k-famished-min 0) ?satiety-was)
  (bind ?max ?horizon)
  (bind 0.0 ?k)
  (repeat k-body-clock-search-steps
    (bind (+ ?k 1.0) ?k)
    (bind (* ?k k-body-clock-step-min) ?m)
    (if (> ?m ?max) (then (break)))
    (bind (/ (+ ?uncharged ?m) k-minutes-per-hour) ?hours)
    (bind (circadian-pressure (+ (time seconds) (seconds ?m min))) ?clock)
    (bind (- 1.0 (clamp (- ?adrenaline (* ?hours k-adrenaline-decay-per-hour)) 0.0 k-adrenaline-max)) ?mask)
    (bind (clamp (+ ?fatigue (* ?hours k-fatigue-accrue-per-hour)) 0.0 k-fatigue-max) ?f)
    (bind (clamp (* ?mask (+ ?f ?clock)) 0.0 k-fatigue-max) ?sleepiness)
    (bind (clamp (+ ?hunger (* ?hours k-hunger-accrue-per-hour)) 0.0 k-hunger-max) ?h)
    (bind (clamp (* ?mask (- ?h (max 0.0 ?clock))) 0.0 k-hunger-max) ?appetite)
    (if (or (not (= (drive-band ?sleepiness k-tired-min k-sleepy-min ?alertness-was) ?alertness-was))
            (not (= (drive-band ?appetite k-hungry-min k-famished-min ?satiety-was) ?satiety-was)))
        (then (bind ?m ?horizon) (break))))
  ?horizon)

(define-func clear-intoxication (?hours)
  (bind (attr @self intoxication) ?intoxication)
  (if (> ?intoxication 0.0)
      (then (set-attr @self intoxication
                      (max 0.0 (- ?intoxication (* ?hours k-intoxication-clear-per-hour)))))))

; Pain is a blow's sting over the ache of his unhealed wounds, the sting fading by its half-life
; over the ?span minutes charged, and a sting within the settled margin is gone. A span charged in
; one lump fades the sting only from the instant pain was last written - a blow late in the span is
; fresh.
(define-func settle-pain (?span)
  (bind (attr @self pain) ?pain)
  (if (> ?pain 0.0)
      (then
        (bind (min ?span (elapsed /minutes /float (attr-timestamp @self pain))) ?stung-for)
        (bind (pow 0.5 (/ ?stung-for k-pain-sting-half-life-min)) ?fade)
        (bind (wound-ache @self) ?ache)
        (bind (+ ?ache (* (max 0.0 (- ?pain ?ache)) ?fade)) ?faded)
        (bind (flip (< (- ?faded ?ache) k-pain-settled-margin) ?ache ?faded) ?settled)
        (if (not (= ?settled ?pain))
            (then (set-attr @self pain ?settled))))))

(define-func /physiology run-physiology (?duration ?act)
  (cond (case (eq ?act SLEEP) 1.0)
        (else                 0.0)): ?recovers
  (/ ?duration k-minutes-per-hour): ?hours
  (circadian-pressure (time seconds)): ?clock

  (clamp (- (attr @self adrenaline) (* ?hours k-adrenaline-decay-per-hour))
         0.0 k-adrenaline-max): ?adren
  (- 1.0 ?adren): ?mask

  (- (* (* ?hours k-fatigue-accrue-per-hour) (- 1.0 ?recovers))
     (* (* ?hours k-fatigue-recover-per-hour) ?recovers)): ?df
  (clamp (+ (attr @self fatigue) ?df) 0.0 k-fatigue-max): ?fatigue
  (clamp (* ?mask (+ ?fatigue ?clock)) 0.0 k-fatigue-max): ?sleepiness

  (clamp (+ (attr @self hunger) (* ?hours k-hunger-accrue-per-hour))
         0.0 k-hunger-max): ?hunger
  (clamp (* ?mask (- ?hunger (max 0.0 ?clock))) 0.0 k-hunger-max): ?appetite

  (set-attr @self adrenaline ?adren)

  (set-attr @self fatigue ?fatigue)
  (set-attr @self sleepiness ?sleepiness)

  (set-attr @self hunger ?hunger)
  (set-attr @self appetite ?appetite)
  (emit-body-bands ?sleepiness ?appetite)
  (clear-intoxication ?hours)
  (settle-pain ?duration)
  (run-leisure-drives ?hours ?act)
  [(body-sight) (body-noticing)])

; (aged-eyesight) - @self's eyesight as age has left it: whole until k-eyesight-decline-start-years,
; then falling to k-eyesight-late-life-factor of it by k-eyesight-decline-end-years, so sharp eyes stay
; the sharper ones to the end.
(define-func aged-eyesight ()
  (* (attr @self eyesight)
     (- 1.0 (* (clamp (/ (- /float (attr @self age) k-eyesight-decline-start-years)
                         (- k-eyesight-decline-end-years k-eyesight-decline-start-years))
                      0.0 1.0)
               (- 1.0 k-eyesight-late-life-factor)))))

; (body-sight) - what multiplies how far @self takes in: his eyes as age has left them, dimmed toward
; k-drunk-sight-floor by drink and toward k-drowsy-sight-floor by sleepiness past
; k-sleepiness-dims-sight-from - blind drunk he takes in at half the distance.
(define-func body-sight ()
  (* (aged-eyesight)
     (- 1.0 (* (clamp (attr @self intoxication) 0.0 1.0) (- 1.0 k-drunk-sight-floor)))
     (- 1.0 (* (clamp (- (attr @self sleepiness) k-sleepiness-dims-sight-from) 0.0 1.0)
               (- 1.0 k-drowsy-sight-floor)))))

; (body-noticing) - the chance a hidden cache in a room @self walks catches his eye, one attempt: one
; low chance, grown by his openness and his eyes, each factor 1.0 at the town's mean.
(define-func body-noticing ()
  (* k-hiding-spot-noticed-chance
     (+ k-noticing-trait-floor (attr @self openness))
     (+ k-noticing-trait-floor (aged-eyesight))))

; True when ?instant lies in any of ?job's working hours.
(define-func working-at (?job ?instant)
  (bind @nothing ?wa-in)
  (for-each ?wh (every {?job working-hours ?})
    (if (within ?instant ?wh.target)
        (then (bind 1 ?wa-in))))
  (substantial ?wa-in))

; True when @self lives by night: his working hours hold last night's midnight or tonight's.
(define-func lives-by-night ()
  (any /most-substantial {@self job ?}): ?lbn-job
  (flip (unsubstantial ?lbn-job)
        @false
        (or (working-at ?lbn-job.target (time date))
            (working-at ?lbn-job.target (+ (next-end (day-interval (time seconds)) (time seconds)) 1)))))

; A jump window opens at the town's rising hour after a month nobody lived: the body is the one a
; night's sleep leaves - rested, calm, sober, as hungry as the night's fast made him, aching only
; from the wounds the month has not healed. A man who lives by night comes to it spent from his
; shift instead, with the debt that sleeps him till his rising hour.
(define-func /window-start morning-body ()
  (* (- k-night-rising-hour (+ /float (hour (time seconds)) (/ /float (minute (time seconds)) k-minutes-per-hour)))
     k-minutes-per-hour): ?until-rising-min
  (flip (lives-by-night)
        (- (* (/ ?until-rising-min k-minutes-per-hour) k-fatigue-recover-per-hour)
           (circadian-pressure (+ (time seconds) (seconds ?until-rising-min min))))
        0.0): ?fatigue
  (circadian-pressure (time seconds)): ?clock
  (clamp (+ ?fatigue ?clock) 0.0 k-fatigue-max): ?sleepiness
  (* k-overnight-fast-hours k-hunger-accrue-per-hour): ?hunger
  (clamp (- ?hunger (max 0.0 ?clock)) 0.0 k-hunger-max): ?appetite
  (set-attr @self adrenaline 0.0)
  (set-attr @self fatigue ?fatigue)
  (set-attr @self sleepiness ?sleepiness)
  (set-attr @self hunger ?hunger)
  (set-attr @self appetite ?appetite)
  (emit-body-bands ?sleepiness ?appetite)
  (if (> (attr @self intoxication) 0.0)
      (then (set-attr @self intoxication 0.0)))
  (settle-pain (elapsed /minutes /float (attr-timestamp @self pain)))
  (morning-leisure-drives))

; STRAIN, 0 fresh .. 1 worn out: a day's toil strains an average man by the afternoon and frays him
; by a long evening's end; an hour at rest takes off what two hours of toil put on.
(define-const k-strain-toil-per-hour 0.08)

(define-const k-strain-rest-per-hour 0.15)

(define-const k-strain-ease-per-hour 0.08)

(define-const k-strain-stress-gain 1.0)

; TEDIUM, 0 engaged .. 1 restless: a day with nothing new in it bores him by the evening.
(define-const k-tedium-per-conscious-hour 0.05)

(define-const k-tedium-play-relief-per-hour 0.3)

(define-const k-tedium-social-relief-per-hour 0.1)

(define-const k-tedium-devotion-relief-per-hour 0.05)

(define-const k-tedium-sleep-relief-per-hour 0.1)

; SOCIAL-HUNGER, -1 crowded .. 1 isolated: a day without a word with anyone leaves an
; average man lonely; an hour's talk with a friend satisfies a day's hunger, and below zero each
; social hour wears him toward crowded.
(define-const k-social-hunger-per-conscious-hour 0.03)

(define-const k-social-relief-per-hour 0.5)

(define-const k-solitude-recovery-per-hour 0.25)

; A trait's swing on a drive's rate, and the bounds every rate multiplier is clamped to.
(define-const k-leisure-trait-swing 0.5)

(define-const k-leisure-rate-mult-min 0.25)

(define-const k-leisure-rate-mult-max 2.0)

; ADRENALINE: a full surge fades over ~1h of non-fight acts (decay per hour).
(define-const k-adrenaline-decay-per-hour 1.0)

(define-const k-adrenaline-max 1.0)

; FATIGUE: a SLEEP act recovers it (6h clears a full 1.0); any other act accrues
; the day's fatigue (~1.0 over a 16h day).
(define-const k-fatigue-recover-per-hour 0.16666667)

(define-const k-fatigue-accrue-per-hour 0.0625)

(define-const k-intoxication-clear-per-hour 0.08)

(define-const k-pain-settled-margin 0.005)

(define-const k-hours-per-day 24.0)

(define-const k-circadian-amp 0.25)

(define-const k-circadian-ramp-hours 1.0)

(define-const k-circadian-morning-hour 6.0)

; The hour a man who lives by night rises at when a window finds him off his shift.
(define-const k-night-rising-hour 12.0)

(define-const k-body-clock-step-min 10.0)

(define-const k-body-clock-search-steps 144.0)

; HUNGER: every act accrues it, sleep included - you rise hungry. Meal acts
; reduce it content-side (set-attr @self hunger ...).
(define-const k-hunger-accrue-per-hour 0.0625)

(define-const k-hunger-max 2.0)

; The fast from supper to rising a window's morning finds him at.
(define-const k-overnight-fast-hours 10.0)

; THE BANDS the mind knows its body by - run-physiology mints them from the ADRENALINE-MASKED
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

(define-func leisure-mult (?swing-sum)
  (clamp (+ 1.0 ?swing-sum) k-leisure-rate-mult-min k-leisure-rate-mult-max))

; His warmth toward the others in his talk through its neutral point, (1 + warmth) / 2.
(define-func company-warmth ()
  (bind (what-talk @self) ?talk)
  (bind 0.0 ?sum)
  (bind 0.0 ?count)
  (if (substantial ?talk)
      (then
        (for-each ?participant (talk-participants ?talk)
          (if (neq ?participant @self)
              (then (bind (+ ?sum (* 0.5 (+ 1.0 (stance ?participant warmth)))) ?sum)
                    (bind (+ ?count 1.0) ?count))))))
  (cond (case (> ?count 0.0) (/ ?sum ?count))
        (else 0.5)))

; Above zero company relieves the hunger; below zero each social hour wears him toward crowded.
(define-func company-relief (?was ?hours ?warmth ?sociability)
  (bind (* k-social-relief-per-hour ?warmth) ?relief-rate)
  (bind (* k-social-relief-per-hour (- k-sociability-max ?sociability) (- 1.0 ?warmth)) ?wear-rate)
  (bind (* ?hours ?relief-rate) ?relief)
  (clamp (cond (case (<= ?was 0.0) (- ?was (* ?hours ?wear-rate)))
               (case (< ?relief ?was) (- ?was ?relief))
               (else (- 0.0 (* (- ?hours (/ ?was ?relief-rate)) ?wear-rate))))
         -1.0 1.0))

(define-func run-leisure-drives (?hours ?act)
  (eq ?act SLEEP): ?asleep
  (min ?hours (/ (construed-minutes toil-act) k-minutes-per-hour)): ?toil
  (min ?hours (/ (construed-minutes rest-act) k-minutes-per-hour)): ?rest
  (min ?hours (/ (construed-minutes play-act) k-minutes-per-hour)): ?play
  (min ?hours (/ (construed-minutes social-act) k-minutes-per-hour)): ?social
  (min ?hours (/ (construed-minutes sensual-act) k-minutes-per-hour)): ?sensual
  (min ?hours (/ (construed-minutes devotion-act) k-minutes-per-hour)): ?devotion
  (min ?hours (/ (construed-minutes exertion-act) k-minutes-per-hour)): ?exertion
  ; Leisure of several kinds at once (a meal is sensual and social) eases him once: never for more
  ; than the span.
  (min ?hours (+ ?play ?sensual ?social ?devotion ?exertion)): ?leisure
  (cond (case (none {@self stress ?}) 0.0)
        (else (pick (any /most-substantial {@self stress ?stress-2}) /(substantial-pick ?stress-2)))): ?stress

  (* ?toil k-strain-toil-per-hour (+ 1.0 (* k-strain-stress-gain ?stress))
     (leisure-mult (* k-leisure-trait-swing (+ (- (attr @self volatility) 0.5) (- (attr @self withdrawal) 0.5))))): ?wear
  (* (- 1.0 (* 0.5 ?stress))
     (+ (* ?rest k-strain-rest-per-hour)
        (* ?leisure k-strain-ease-per-hour))): ?ease
  (clamp (- (+ (attr @self strain) ?wear) ?ease) 0.0 1.0): ?strain

  (* ?hours k-tedium-per-conscious-hour
     (leisure-mult (* k-leisure-trait-swing (+ (- (attr @self openness) 0.5) (- (attr @self enthusiasm) 0.5)
                                              (- 0.5 (attr @self industriousness)))))): ?dull
  (+ (* ?play k-tedium-play-relief-per-hour)
     (* ?social k-tedium-social-relief-per-hour)
     (* ?devotion k-tedium-devotion-relief-per-hour)): ?stir
  (clamp (+ (attr @self tedium) (flip ?asleep (- 0.0 (* ?hours k-tedium-sleep-relief-per-hour)) (- ?dull ?stir))) 0.0 1.0): ?tedium

  ; His hours in company relieve or crowd him, then his hours alone recover him from crowding or
  ; make him hungrier for company.
  (attr @self social-hunger): ?was
  (max 0.0 (- ?hours ?social)): ?alone
  (flip (> ?social 0.0)
        (company-relief ?was ?social (company-warmth) (sociability (attr @self enthusiasm) (attr @self withdrawal)))
        ?was): ?in-company
  (cond (case ?asleep ?was)
        (case (< ?in-company 0.0) (min 0.0 (+ ?in-company (* ?alone k-solitude-recovery-per-hour
                                                          (leisure-mult (* k-leisure-trait-swing
                                                                           (- (attr @self withdrawal) (attr @self enthusiasm))))))))
        (else (min 1.0 (+ ?in-company (* ?alone k-social-hunger-per-conscious-hour
                                        (leisure-mult (* k-leisure-trait-swing (- (attr @self enthusiasm) 0.5)))))))): ?social-hunger

  (set-attr @self strain ?strain)
  (set-attr @self tedium ?tedium)
  (set-attr @self social-hunger ?social-hunger)
  (emit-leisure-bands ?strain ?tedium ?social-hunger))

(define-func morning-leisure-drives ()
  (set-attr @self strain 0.0)
  (set-attr @self tedium 0.0)
  (set-attr @self social-hunger 0.0)
  (emit-leisure-bands 0.0 0.0 0.0))

; The soreness an unhealed ?wound on ?part aches with, else 0.
(define-func wound-soreness (?part ?wound)
  (bind 0.0 ?aching)
  (if (and (table-match wound-healing wound ?wound soreness ?soreness)
           (not (wound-healed ?part ?wound)))
      (then (bind ?soreness ?aching)))
  ?aching)

; The ache of ?body's unhealed wounds, the largest soreness among them.
(define-func wound-ache (?body)
  (bind 0.0 ?ache)
  (for-each ?part (spatial ?body parts /env)
    (for-each ?wound (attr-values ?part blemish)
      (bind (max ?ache (wound-soreness ?part ?wound)) ?ache)))
  ?ache)
