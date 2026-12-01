; ----------------------------------------------------------------------------
; go-drink - a session in the bar-room of a pub: a few drinks, one an hour (pubbing.ms2, with the
; bar's glasses standing full in place of a bartender's service). With his hand free he takes a
; full glass - the drink he is drawn to most likely - and drinks it; an empty glass he sets down.
; Raised by want-drink and relapse. It requires that he stands in a bar-room for as long as it runs
; (stands-in-room-of), which enter-room-kind achieves before go-drink is proposed and again
; whenever something takes him out; a pub he cannot get into holds it out with the outing.
; ----------------------------------------------------------------------------

; How many drinks a session runs to, and the minutes between one and the next.
(define-const k-session-drinks 3)
(define-const k-drink-interval-minutes 60)

(task {@self go-drink}:?go-drink
  (belief-timeout 3 h)
  (running-requirements (stands-in-room-of [k bar-room] [k pub-building]))
  ; Ending with a glass in hand, he sets it down - on the nearest free table-top, else the floor -
  ; before anything else takes him.
  (closing-transition
    (give-up 10 min)
    (sequence
      (stage
        (effects
          (bind (held-glass @self) ?glass)
          (if (substantial ?glass)
              (then (claim (set-down-spot ?glass (spatial @self space)) ?glass): ?spot
                    (if (is-spot ?spot)
                        (then (maintain-proposal {@self put ?glass ?spot})))))))
      (stage
        (effects (done-closing-transition ?go-drink)))))
  (and
    ; The session's drinks drunk and the last glass set down: he is done.
    (try
      (belief {@self put ? ? /succ /caused_by ?go-drink}
        (when (>= (session-drink-count ?go-drink) k-session-drinks))
        (effects (set-outcome ?go-drink /succ))))
    ; A full glass in hand: drink it.
    (try
      (role ?fluid [k fluid] (= (what-drinker ?fluid) @self)
        (effects (maintain-proposal {@self DRINK ?fluid}))))
    ; An empty glass in hand: set it down on the nearest free table-top, else the floor.
    (try
      (role ?glass [k drinking-glass] (= (spatial ?glass held-by) @self)
        (when (unsubstantial (glass-drink ?glass)))
        (when (poll (claim (set-down-spot ?glass (spatial @self space)) ?glass): ?spot))
        (effects (maintain-proposal {@self put ?glass ?spot}))))
    ; No glass in hand and a hand free, the session not done and the hour since the last drink
    ; gone: fetch a full glass off the bar, the drink he is drawn to most likely - presented, one
    ; he can stand by, since a presented get fails a glass with no stance within reach.
    (sequence
      (lod unpresented)
      (when (unsubstantial (held-glass @self)))
      (when (is-object (free-hand)))
      (when (< (session-drink-count ?go-drink) k-session-drinks))
      (when (>= (minutes-since-session-drink ?go-drink) k-drink-interval-minutes))
      (stage
        (role ?glass [k drinking-glass] (spatial ?glass space (spatial @self space))
                                        (unsubstantial (spatial ?glass gripped-by))
                                        (claimable ?glass)
                                        -{@self get ?glass /fail /caused_by ?go-drink}
                                        (substantial (glass-drink ?glass))
                                        (select (score (drink-appeal (kind (glass-drink ?glass))))
                                                (policy roulette)))
        (effects (maintain-proposal {@self get ?glass}))))
    (sequence
      (lod presented)
      (when (unsubstantial (held-glass @self)))
      (when (is-object (free-hand)))
      (when (< (session-drink-count ?go-drink) k-session-drinks))
      (when (>= (minutes-since-session-drink ?go-drink) k-drink-interval-minutes))
      (stage
        (role ?glass [k drinking-glass] (spatial ?glass space (spatial @self space))
                                        (unsubstantial (spatial ?glass gripped-by))
                                        (claimable ?glass)
                                        -{@self get ?glass /fail /caused_by ?go-drink}
                                        (substantial (glass-drink ?glass))
                                        (stand-spot-in-reach-exists ?glass)
                                        (select (score (drink-appeal (kind (glass-drink ?glass))))
                                                (policy roulette)))
        (effects (maintain-proposal {@self get ?glass}))))
    ; STAY: he keeps to the bar-room while he is at it; nothing below his outing's band walks him out.
    (try (declare-utility fallback)
         (effects (maintain-proposal {@self DWELL (spatial @self space) (+ (time hour) 1)})))))

; The drink a glass holds, as @self knows it: the fluid it grips, or @nothing.
(define-func glass-drink (?glass)
  (bind @nothing ?drink)
  (for-each ?held (tolerate (spatial ?glass grip))
    (if (is-a ?held [k fluid])
        (then (bind ?held ?drink) (break))))
  ?drink)

; The man whose hand holds the glass that grips ?fluid, or @nothing.
(define-func what-drinker (?fluid)
  (bind (tolerate (spatial ?fluid gripped-by)) ?glass)
  (flip (substantial ?glass) (tolerate (spatial ?glass held-by)) @nothing))

; The glass ?hand grips, or @nothing.
(define-func glass-in-hand (?hand)
  (bind @nothing ?held)
  (for-each ?thing (tolerate (spatial ?hand grip))
    (if (is-a ?thing [k drinking-glass])
        (then (bind ?thing ?held) (break))))
  ?held)

; The glass ?who holds, or @nothing.
(define-func held-glass (?who)
  (bind (glass-in-hand (spatial ?who right-hand)) ?held)
  (flip (substantial ?held) ?held (glass-in-hand (spatial ?who left-hand))))

; The drinks of a session, and the minutes since the last of them (a day when none yet).
(define-func session-drink-count (?session)
  (count (every {@self DRINK ? /succ /caused_by ?session})))

(define-func minutes-since-session-drink (?session)
  (bind 1440 ?since)
  (for-each ?DRINK (every {@self DRINK ? /succ /caused_by ?session})
    (bind (min ?since (elapsed /minutes ?DRINK)) ?since))
  ?since)

(define-const k-craving-drink-pull 3.0)

(define-func drink-appeal (?drink-kind)
  (* (+ k-drink-appeal-floor (+ 1.0 (stance ?drink-kind warmth)))
     (flip (and {@self craving [k alcohol]} (is-a ?drink-kind [k alcoholic-drink])) k-craving-drink-pull 1.0)))
