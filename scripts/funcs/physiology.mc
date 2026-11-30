; ----------------------------------------------------------------------------
; run_physiology (define-func) - the bodily-drive advance, authored as content.
;
; Invoked by the engine (call_hs_func, cached index) at EACH act completion, on
; the completing actor, with ?duration = the act's elapsed minutes and ?recovers = 1
; iff it was a SLEEP act (else 0). A plain callable func - no act-belief, no
; deliberation; C++ only supplies the two per-completion scalars.
;
; The drives (the ONE seam where the body advances):
;  - ADRENALINE decays toward 0 over ~1h of non-fight acts (the fight / flee /
;    scream acts pump it to 1 content-side). It MASKS the felt drives: the raw
;    fatigue / hunger DEBTS keep accruing, but sleepiness / appetite = debt*mask,
;    so a combatant reads calm until the surge fades - then the debt lands at
;    once (the post-fight crash).
;  - FATIGUE: a SLEEP act recovers it, any other act accrues waking fatigue.
;    Sleepiness = mask * (fatigue + the body clock's pressure) drives the sleep pull.
;  - HUNGER: every act accrues it, sleep included (you wake hungry). Meal acts
;    reduce it content-side. Appetite = mask * hunger, held down through his night,
;    gates the meal aspect.
;
; ATTRS and the BANDS the mind knows them by. The engine charges every body hourly, asleep or awake.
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

; How long a sleep begun now lasts: until the debt left and the body clock together no longer
; press, and never shorter than the inertia floor.
(define-func sleep-duration-min ()
  (attr @self fatigue): ?f
  (bind 0.0 ?k)
  (bind (* k-body-clock-search-steps k-body-clock-step-min) ?min)
  (repeat k-body-clock-search-steps
    (bind (+ ?k 1.0) ?k)
    (bind (* ?k k-body-clock-step-min) ?m)
    (bind (max 0.0 (- ?f (* (/ ?m k-minutes-per-hour) k-fatigue-recover-per-hour))) ?left)
    (if (and (>= ?m k-sleep-inertia-min)
             (<= (+ ?left (circadian-pressure (+ (time seconds) (seconds ?m min)))) 0.0))
        (then (bind ?m ?min) (break))))
  ?min)

(define-func emit-body-bands (?sleepiness ?appetite)
  (mint-band {@self alertness} ?sleepiness [k sleepy] k-sleepy-min [k tired] k-tired-min [k alert] -1)
  (mint-band {@self satiety} ?appetite [k famished] k-famished-min [k hungry] k-hungry-min [k sated] -1))

; The band a drive ?v stands in - 0 below ?low, 1 below ?high, 2 above - as mint-band settles
; it: within the dead band of a threshold it keeps the band ?was.
(define-func drive-band (?v ?low ?high ?was)
  (bind (band-dead-band) ?dead)
  (cond (case (>= ?v (+ ?high ?dead)) 2)
        (case (and (>= ?v (+ ?low ?dead)) (< ?v (- ?high ?dead))) 1)
        (case (< ?v (- ?low ?dead)) 0)
        (else ?was)))

; How long a waking act begun now may run before his body crosses a band he knows it by -
; alertness or satiety - stepped forward through the same drives run_physiology advances, from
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

(define-func /physiology run_physiology (?duration ?act)
  ; WHICH ACT RECOVERS THE BODY IS CONTENT, so it is decided here. The engine used to
  ; answer this by comparing the concluded act against a hardcoded SLEEP and handing
  ; down a 0/1; it now hands down the act LABEL and asks nothing.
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
  (run-leisure-drives ?hours ?act))

; True when ?instant lies in any of ?job's working hours.
(define-func working-at (?job ?instant)
  (bind @nothing ?wa-in)
  (for-each ?wh (every {?job working-hours ?})
    (if (within ?instant ?wh.target)
        (then (bind 1 ?wa-in))))
  (substantial ?wa-in))

; True when @self lives by night: his working hours hold last night's midnight or tonight's.
(define-func lives-by-night ()
  (flip (none {@self job ?})
        @false
        (or (working-at (any {@self job ?}).target (time date))
            (working-at (any {@self job ?}).target (+ (next-end (day-interval (time seconds)) (time seconds)) 1)))))

; A jump window opens at the town's waking hour after a month nobody lived: the body is the one a
; night's sleep leaves - rested, calm, sober, as hungry as the night's fast made him, aching only
; from the wounds the month has not healed. A man who lives by night comes to it spent from his
; shift instead, with the debt that sleeps him till his waking hour.
(define-func /window-start morning_body ()
  (* (- k-night-waking-hour (+ /float (hour (time seconds)) (/ /float (minute (time seconds)) k-minutes-per-hour)))
     k-minutes-per-hour): ?until-waking-min
  (flip (lives-by-night)
        (- (* (/ ?until-waking-min k-minutes-per-hour) k-fatigue-recover-per-hour)
           (circadian-pressure (+ (time seconds) (seconds ?until-waking-min min))))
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
