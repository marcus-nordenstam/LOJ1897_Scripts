; ----------------------------------------------------------------------------
; go-drink - a session in the bar-room of a pub: a few drinks, one an hour (pubbing.ms2, with the
; bar's glasses standing full in place of a bartender's service). With his hand free he takes a
; full glass - the drink he is drawn to most likely - and drinks it; an empty glass he sets down.
; Raised by want-drink and relapse. It requires that he stands in a bar-room for as long as it runs
; (stands-in-room-of), which enter-room-kind achieves before go-drink is proposed and again
; whenever something takes him out; a pub he cannot get into holds it out with the outing. With no full
; glass to be had he waits for one a while, and then has no way forward and gives the outing up.
; ----------------------------------------------------------------------------

; How many drinks a session runs to, and the minutes between one and the next.
(define-const k-session-drinks 3)
(define-const k-drink-interval-minutes 60)
; How long he waits for a full glass to be had.
(define-const k-glass-minutes 10)

(task {@self go-drink}:?go-drink
  (try-again-after 3 h)
  (belief-timeout 3 h)
  (running-requirements (stands-in-room-of bar-room pub-building))
  ; Ending with a glass in hand, he sets it down - on the nearest free table-top, else the floor -
  ; before anything else takes him.
  (closing-transition
    (give-up 10 min)
    (sequence
      (stage
        (effects
          (bind ?glass (held-glass @self))
          (if (substantial ?glass)
              (then (claim (set-down-spot ?glass (spatial @self space)) ?glass): ?spot
                    (if (is-spot ?spot)
                        (then (maintain-proposal {@self put ?glass ?spot})))))))
      (stage
        (effects (done-closing-transition ?go-drink)))))
  (and
    ; The session's drinks drunk and the last glass set down: he is done.
    (try
      (belief {@self put ? ? /succ /(caused-by ?go-drink)}
        (belief (>= (session-drink-count ?go-drink) k-session-drinks))
        (effects (set-outcome ?go-drink /succ))))
    ; A full glass in hand: drink it.
    (try
      (bind ?fluid (glass-drink (held-glass @self)))
      (when (substantial ?fluid))
      (effects (maintain-proposal {@self DRINK ?fluid})))
    ; An empty glass in hand: set it down on the nearest free table-top, else the floor.
    (try
      (role ?glass ^drinking-glass (= (spatial ?glass held-by) @self)
        (belief (unsubstantial (glass-drink ?glass)))
        (bind ?spot (claim (set-down-spot ?glass (spatial @self space)) ?glass))
        (when (substantial ?spot))
        (effects (maintain-proposal {@self put ?glass ?spot}))))
    ; No glass in hand and a hand free, the session not done and the hour since the last drink
    ; gone: fetch a full glass off the bar, the drink he is drawn to most likely - presented, one
    ; he can stand by, since a presented get fails a glass with no stance within reach.
    (sequence
      (lod unpresented)
      (belief (unsubstantial (held-glass @self)))
      (belief (is-object (free-hand)))
      (bind ?bar (spatial @self space))
      (belief (< (session-drink-count ?go-drink) k-session-drinks))
      (bind ?last-drink (last-of <{@self DRINK ? /succ /(caused-by ?go-drink)}>:@o))
      (when (or (unsubstantial ?last-drink) (>= (elapsed /minutes ?last-drink) k-drink-interval-minutes)))
      (stage
        (wait-on ?bar get k-glass-minutes min)
        (role ?glass ^drinking-glass (spatial ?glass space (spatial @self space))
                                        (unsubstantial (spatial ?glass gripped-by))
                                        (claimable ?glass)
                                        -{@self get ?glass /fail /(caused-by ?go-drink)}
                                        (substantial (glass-drink ?glass))
                                        (select (score (drink-appeal (kind (glass-drink ?glass))))
                                                (policy roulette)))
        (effects (maintain-proposal {@self get ?glass}))))
    (sequence
      (lod presented)
      (belief (unsubstantial (held-glass @self)))
      (belief (is-object (free-hand)))
      (bind ?bar (spatial @self space))
      (belief (< (session-drink-count ?go-drink) k-session-drinks))
      (bind ?last-drink (last-of <{@self DRINK ? /succ /(caused-by ?go-drink)}>:@o))
      (when (or (unsubstantial ?last-drink) (>= (elapsed /minutes ?last-drink) k-drink-interval-minutes)))
      (stage
        (wait-on ?bar get k-glass-minutes min)
        (role ?glass ^drinking-glass (spatial ?glass space (spatial @self space))
                                        (unsubstantial (spatial ?glass gripped-by))
                                        (claimable ?glass)
                                        -{@self get ?glass /fail /(caused-by ?go-drink)}
                                        (substantial (glass-drink ?glass))
                                        (stand-spot-in-reach-exists ?glass)
                                        (select (score (drink-appeal (kind (glass-drink ?glass))))
                                                (policy roulette)))
        (effects (maintain-proposal {@self get ?glass}))))))

; The drink a glass holds, as @self knows it: the fluid it grips, or @nothing.
(define-func glass-drink (?glass)
  (bind ?drink @nothing)
  (for-each ?held (tolerate (spatial ?glass grip))
    (if (is-a ?held fluid)
        (then (bind ?drink ?held) (break))))
  ?drink)

; The man whose hand holds the glass that grips ?fluid, or @nothing.
(define-func what-drinker (?fluid)
  (bind ?glass (tolerate (spatial ?fluid gripped-by)))
  (flip (substantial ?glass) (tolerate (spatial ?glass held-by)) @nothing))

; The glass ?hand grips, or @nothing.
(define-func glass-in-hand (?hand)
  (bind ?held @nothing)
  (for-each ?thing (tolerate (spatial ?hand grip))
    (if (is-a ?thing drinking-glass)
        (then (bind ?held ?thing) (break))))
  ?held)

; The glass ?who holds, or @nothing.
(define-func held-glass (?who)
  (bind ?held (glass-in-hand (spatial ?who right-hand)))
  (flip (substantial ?held) ?held (glass-in-hand (spatial ?who left-hand))))

; The last drink @self drank, the word none when he remembers none.
(define-func last-drink ()
  (bind ?drink (last-of <{@self DRINK ? /succ /ever}>:@o))
  (flip (is-belief ?drink) ?drink none))

; (out-for-drink ?last-drink) - whether what @self wants since ?last-drink, the last he had when he began to
; want one, still takes him out: he has had none since, or is out drinking. Called away with a drink in
; him, he has had his outing.
(define-func out-for-drink (?last-drink)
  (bind ?latest (last-drink))
  (cond (case (substantial (any {@self go-drink ?})) @true)
        (case (and (is-belief ?latest) (is-belief ?last-drink)) (eq ?latest ?last-drink))
        (else (not (is-belief ?latest)))))

; (drinking) - @self is out drinking and has his drink, or has had one: no crowd turns him out.
(define-func drinking ()
  (bind ?go-drink (any {@self go-drink ?}))
  (and (is-belief ?go-drink)
       (or (substantial (held-glass @self)) (> (session-drink-count ?go-drink) 0))))

; The drinks of a session.
(define-func session-drink-count (?session)
  (count (every {@self DRINK ? /succ /(caused-by ?session)})))

(define-const k-craving-drink-pull 3.0)

(define-func drink-appeal (?drink-kind)
  (* (+ k-drink-appeal-floor (+ 1.0 (stance ?drink-kind warmth)))
     (flip (and {@self craving alcohol} (is-a ?drink-kind alcoholic-drink)) k-craving-drink-pull 1.0)))
