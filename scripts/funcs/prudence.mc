; ----------------------------------------------------------------------------
; prudence - how carefully a man keeps his money, judged by the games of chance an observer has seen him play over
; the days the observer lived in the last quarter, as a rate: one who sits at the tables every few days is reckless
; with it. A game is a game of chance when it is played for money; PLAY-GAME is the pub's game, always for stakes.
; ----------------------------------------------------------------------------

; The games a day at which prudence reaches nothing.
(define-const k-reckless-games-per-day 0.5)

(define-func games-within-lookback (?player)
  (bind 0.0 ?games)
  (for-each ?PLAY-GAME (every {?player PLAY-GAME /ever})
    (if (< (elapsed /days ?PLAY-GAME) k-sobriety-lookback-days)
        (then (bind (+ ?games 1.0) ?games))))
  ?games)

; 1 for a man who does not gamble, falling to 0 at k-reckless-games-per-day.
(define-func what-prudence (?player)
  (bind (/ (games-within-lookback ?player) (max 1.0 (nights-slept-within-lookback))) ?rate)
  (clamp (- 1.0 (/ ?rate k-reckless-games-per-day)) 0.0 1.0))
