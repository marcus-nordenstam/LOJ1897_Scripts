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
; ATTRS, the BANDS the mind knows them by, and the one think alarm a waking books for his
; bedtime. The drives are imperceptible scalars: the mind holds only {@self alertness <band>}
; and {@self satiety <band>}, minted here with the band dead-band, so a belief is written only
; when a drive crosses a threshold.
; ----------------------------------------------------------------------------

(include "../macros/physiology-macros.mc")

; The hour of the instant ?t on @self's own clock, 0 .. 24.
(define-func circadian-hour (?t)
  (modulo (- (+ /float (hour ?t) (/ /float (minute ?t) (minutes_per_hour))) (attr @self chronotype))
          (hours_per_day)))

; The body clock's pressure toward sleep at the instant ?t: +amp at night, -amp by day,
; ramping across his midnight and his morning hour.
(define-func circadian-pressure (?t)
  (circadian-hour ?t): ?u
  (cond (case (< ?u (circadian_ramp_hours))
              (* (circadian_amp) (/ ?u (circadian_ramp_hours))))
        (case (< ?u (- (circadian_morning_hour) (circadian_ramp_hours)))
              (circadian_amp))
        (case (< ?u (+ (circadian_morning_hour) (circadian_ramp_hours)))
              (* (circadian_amp) (/ (- (circadian_morning_hour) ?u) (circadian_ramp_hours))))
        (case (< ?u (- (hours_per_day) (circadian_ramp_hours)))
              (- 0.0 (circadian_amp)))
        (else (* (circadian_amp) (/ (- ?u (hours_per_day)) (circadian_ramp_hours))))))

; On waking, book the think at which the day's fatigue and his body clock will carry him into
; the tired band, so he goes to bed within a step of it rather than at the next heartbeat.
(define-func book-bedtime-alarm (?fatigue ?mask)
  (bind 0.0 ?k)
  (repeat (body_clock_search_steps)
    (bind (+ ?k 1.0) ?k)
    (bind (* ?k (body_clock_step_min)) ?m)
    (bind (+ (time seconds) (seconds ?m min)) ?at)
    (bind (+ ?fatigue (* (/ ?m (minutes_per_hour)) (fatigue_accrue_per_hour))) ?f)
    (if (>= (* ?mask (+ ?f (circadian-pressure ?at))) (+ (tired_min) (band-dead-band)))
        (then (set-think-alarm ?at) (break)))))

; How long a sleep begun now lasts: until the debt left and the body clock together no longer
; press, and never shorter than the inertia floor.
(define-func sleep-duration-min ()
  (attr @self fatigue): ?f
  (bind 0.0 ?k)
  (bind (* (body_clock_search_steps) (body_clock_step_min)) ?min)
  (repeat (body_clock_search_steps)
    (bind (+ ?k 1.0) ?k)
    (bind (* ?k (body_clock_step_min)) ?m)
    (bind (max 0.0 (- ?f (* (/ ?m (minutes_per_hour)) (fatigue_recover_per_hour)))) ?left)
    (if (and (>= ?m (sleep_inertia_min))
             (<= (+ ?left (circadian-pressure (+ (time seconds) (seconds ?m min)))) 0.0))
        (then (bind ?m ?min) (break))))
  ?min)

(define-func emit-body-bands (?sleepiness ?appetite)
  (mint-band {@self alertness} ?sleepiness [k sleepy] (sleepy_min) [k tired] (tired_min) [k alert] -1)
  (mint-band {@self satiety} ?appetite [k famished] (famished_min) [k hungry] (hungry_min) [k sated] -1))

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
  (bind (drive-band (attr @self sleepiness) (tired_min) (sleepy_min) 0) ?alertness-was)
  (bind (drive-band (attr @self appetite) (hungry_min) (famished_min) 0) ?satiety-was)
  (bind ?max ?horizon)
  (bind 0.0 ?k)
  (repeat (body_clock_search_steps)
    (bind (+ ?k 1.0) ?k)
    (bind (* ?k (body_clock_step_min)) ?m)
    (if (> ?m ?max) (then (break)))
    (bind (/ (+ ?uncharged ?m) (minutes_per_hour)) ?hours)
    (bind (circadian-pressure (+ (time seconds) (seconds ?m min))) ?clock)
    (bind (- 1.0 (clamp (- ?adrenaline (* ?hours (adrenaline_decay_per_hour))) 0.0 (adrenaline_max))) ?mask)
    (bind (clamp (+ ?fatigue (* ?hours (fatigue_accrue_per_hour))) 0.0 (fatigue_max)) ?f)
    (bind (clamp (* ?mask (+ ?f ?clock)) 0.0 (fatigue_max)) ?sleepiness)
    (bind (clamp (+ ?hunger (* ?hours (hunger_accrue_per_hour))) 0.0 (hunger_max)) ?h)
    (bind (clamp (* ?mask (- ?h (max 0.0 ?clock))) 0.0 (hunger_max)) ?appetite)
    (if (or (not (= (drive-band ?sleepiness (tired_min) (sleepy_min) ?alertness-was) ?alertness-was))
            (not (= (drive-band ?appetite (hungry_min) (famished_min) ?satiety-was) ?satiety-was)))
        (then (bind ?m ?horizon) (break))))
  ?horizon)

(define-func clear-intoxication (?hours)
  (bind (attr @self intoxication) ?intoxication)
  (if (> ?intoxication 0.0)
      (then (set-attr @self intoxication
                      (max 0.0 (- ?intoxication (* ?hours (intoxication_clear_per_hour))))))))

; Pain is a blow's sting over the ache of his unhealed wounds, the sting fading by its half-life
; over the ?span minutes charged, and a sting within the settled margin is gone. A span charged in
; one lump fades the sting only from the instant pain was last written - a blow late in the span is
; fresh.
(define-func settle-pain (?span)
  (bind (attr @self pain) ?pain)
  (if (> ?pain 0.0)
      (then
        (bind (min ?span (elapsed /minutes /float (attr-timestamp @self pain))) ?stung-for)
        (bind (pow 0.5 (/ ?stung-for (pain_sting_half_life_min))) ?fade)
        (bind (wound-ache @self) ?ache)
        (bind (+ ?ache (* (max 0.0 (- ?pain ?ache)) ?fade)) ?faded)
        (bind (flip (< (- ?faded ?ache) (pain_settled_margin)) ?ache ?faded) ?settled)
        (if (not (= ?settled ?pain))
            (then (set-attr @self pain ?settled))))))

(define-func /physiology run_physiology (?duration ?act)
  ; WHICH ACT RECOVERS THE BODY IS CONTENT, so it is decided here. The engine used to
  ; answer this by comparing the concluded act against a hardcoded SLEEP and handing
  ; down a 0/1; it now hands down the act LABEL and asks nothing.
  (cond (case (eq ?act SLEEP) 1.0)
        (else                 0.0)): ?recovers
  (/ ?duration (minutes_per_hour)): ?hours
  (circadian-pressure (time seconds)): ?clock

  (clamp (- (attr @self adrenaline) (* ?hours (adrenaline_decay_per_hour)))
         0.0 (adrenaline_max)): ?adren
  (- 1.0 ?adren): ?mask

  (- (* (* ?hours (fatigue_accrue_per_hour)) (- 1.0 ?recovers))
     (* (* ?hours (fatigue_recover_per_hour)) ?recovers)): ?df
  (clamp (+ (attr @self fatigue) ?df) 0.0 (fatigue_max)): ?fatigue
  (clamp (* ?mask (+ ?fatigue ?clock)) 0.0 (fatigue_max)): ?sleepiness

  (clamp (+ (attr @self hunger) (* ?hours (hunger_accrue_per_hour)))
         0.0 (hunger_max)): ?hunger
  (clamp (* ?mask (- ?hunger (max 0.0 ?clock))) 0.0 (hunger_max)): ?appetite

  (set-attr @self adrenaline ?adren)

  (set-attr @self fatigue ?fatigue)
  (set-attr @self sleepiness ?sleepiness)

  (set-attr @self hunger ?hunger)
  (set-attr @self appetite ?appetite)
  (emit-body-bands ?sleepiness ?appetite)
  (clear-intoxication ?hours)
  (settle-pain ?duration)
  (run-leisure-drives ?hours ?act)
  (if (eq ?act SLEEP) (then (book-bedtime-alarm ?fatigue ?mask))))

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
  (* (- (night_waking_hour) (+ /float (hour (time seconds)) (/ /float (minute (time seconds)) (minutes_per_hour))))
     (minutes_per_hour)): ?until-waking-min
  (flip (lives-by-night)
        (- (* (/ ?until-waking-min (minutes_per_hour)) (fatigue_recover_per_hour))
           (circadian-pressure (+ (time seconds) (seconds ?until-waking-min min))))
        0.0): ?fatigue
  (circadian-pressure (time seconds)): ?clock
  (clamp (+ ?fatigue ?clock) 0.0 (fatigue_max)): ?sleepiness
  (* (overnight_fast_hours) (hunger_accrue_per_hour)): ?hunger
  (clamp (- ?hunger (max 0.0 ?clock)) 0.0 (hunger_max)): ?appetite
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
