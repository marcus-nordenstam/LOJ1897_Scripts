; ----------------------------------------------------------------------------
; SLEEP (action) - the sleep act of the FATIGUE / REST aspect, proposed by go-to-bed
; (tasks/go-to-bed-task.mc) in a bedroom, and for a small child where he is (drivers/small-child-driver.mc).
; ----------------------------------------------------------------------------

; The act computes its NATURAL duration from the sleeper's own body (sleep-duration-min,
; funcs/physiology.mc): the debt left and his body clock - no schedule, no beliefs. A sleep
; begun in the evening ends the NEXT MORNING, and a window simulates one day: crossing out of it
; is proper to sleeping, not a mistake, so the window-exit pass concludes this act at the hour
; its duration gave it rather than cutting it off at midnight.
(action {@self SLEEP}:?SLEEP
  (try-again-after 10 min)
  (belief-timeout 10 h)
  (construed-act rest-act)
  (motor all)
  (init (set-attr @self awareness asleep) (lose-sight))
  (cease (set-attr @self awareness conscious))
  (presentation
    (preroll 0.0) (in 0.0) (out 0.0))
  (flags succeed-on-window-exit)
  (duration (seconds (floor (sleep-duration-min)) min))
  (cap-outcome succ))

; SLEEP: a man goes to bed once his alertness band turns tired, and urgently once it turns
; sleepy; an unslept debt turns it in the day, and that is a nap. A sleep ends once the debt
; left and the body clock together no longer press, never before the inertia floor.
(define-const k-sleep-inertia-min 120.0)

; How long a sleep begun now lasts: until the debt left and the body clock together no longer
; press, and never shorter than the inertia floor.
(define-func sleep-duration-min ()
  (attr @self fatigue): ?f
  (bind ?k 0.0)
  (bind ?min (* k-body-clock-search-steps k-body-clock-step-min))
  (repeat k-body-clock-search-steps
    (bind ?k (+ ?k 1.0))
    (bind ?m (* ?k k-body-clock-step-min))
    (bind ?left (max 0.0 (- ?f (* (/ ?m k-minutes-per-hour) k-fatigue-recover-per-hour))))
    (if (and (>= ?m k-sleep-inertia-min)
             (<= (+ ?left (circadian-pressure (+ (time seconds) (seconds ?m min)))) 0.0))
        (then (bind ?min ?m) (break))))
  ?min)
