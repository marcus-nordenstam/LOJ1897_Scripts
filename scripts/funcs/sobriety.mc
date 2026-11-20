; ----------------------------------------------------------------------------
; sobriety - a man judged by his drinking alone: the alcoholic drinks taken over the days lived in
; the last quarter, as a rate. A lived day is a night slept, so the rate reads alike on the jump
; clock, which lives one week a quarter, and on the real clock, which lives them all. @self counts
; the drinks he remembers taking; an observer counts the drinks he saw the man take, over the days
; he himself lived.
; ----------------------------------------------------------------------------

(define-macro sobriety_lookback_days () 91)
; The drinks a day at which sobriety reaches nothing.
(define-macro heavy_drinks_per_day () 4.0)

; A drink seen taken without seeing what it was is not known to be alcoholic.
(define-func alcoholic-drinks-within-lookback (?drinker)
  (bind 0 ?drinks)
  (for-each ?DRINK (every {?drinker DRINK ? /ever})
    (if (and (< (elapsed /days ?DRINK) (sobriety_lookback_days))
             (not (unknown ?DRINK.target))
             (is-a ?DRINK.target [k alcoholic-drink]))
        (then (bind (+ ?drinks 1) ?drinks))))
  ?drinks)

(define-func nights-slept-within-lookback ()
  (bind 0 ?nights)
  (for-each ?SLEEP (every {@self SLEEP /succ /ever})
    (if (< (elapsed /days ?SLEEP) (sobriety_lookback_days))
        (then (bind (+ ?nights 1) ?nights))))
  ?nights)

; 1 for a man who does not drink, falling to 0 at heavy_drinks_per_day.
(define-func sobriety-of (?drinker)
  (bind (/ /float (alcoholic-drinks-within-lookback ?drinker) (max 1 (nights-slept-within-lookback))) ?rate)
  (clamp (- 1.0 (/ ?rate (heavy_drinks_per_day))) 0.0 1.0))
