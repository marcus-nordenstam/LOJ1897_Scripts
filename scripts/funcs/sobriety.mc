; ----------------------------------------------------------------------------
; sobriety - a man judged by his drinking alone: the alcoholic drinks taken, and the drunken
; staggers he was seen in, over the days lived in the last quarter, as a rate. A lived day is a night slept, so the rate reads alike on the jump
; clock, which lives one week a quarter, and on the real clock, which lives them all. @self counts
; the drinks he remembers taking; an observer counts the drinks he saw the man take, over the days
; he himself lived.
; ----------------------------------------------------------------------------

(include "../macros/physiology-macros.mc")

(define-macro sobriety_lookback_days () 91)
; The drinks a day at which sobriety reaches nothing.
(define-macro heavy_drinks_per_day () 4.0)

; A drink seen taken without seeing what it was is not known to be alcoholic.
(define-func alcoholic-drinks-within-lookback (?drinker)
  (bind 0.0 ?drinks)
  (for-each ?DRINK (every {?drinker DRINK ? /ever})
    (if (and (< (elapsed /days ?DRINK) (sobriety_lookback_days))
             (not (unknown ?DRINK.target))
             (is-a ?DRINK.target [k alcoholic-drink]))
        (then (bind (+ ?drinks 1.0) ?drinks))))
  ?drinks)

(define-func nights-slept-within-lookback ()
  (bind 0.0 ?nights)
  (for-each ?SLEEP (every {@self SLEEP /succ /ever})
    (if (< (elapsed /days ?SLEEP) (sobriety_lookback_days))
        (then (bind (+ ?nights 1.0) ?nights))))
  ?nights)

(define-func drunken-staggers-within-lookback (?drinker)
  (bind 0.0 ?staggers)
  (for-each ?gait (every {?drinker gait [k drunken-stagger] /ever})
    (if (< (elapsed /days ?gait) (sobriety_lookback_days))
        (then (bind (+ ?staggers 1.0) ?staggers))))
  ?staggers)

; 1 for a man who does not drink, falling to 0 at heavy_drinks_per_day. A drunken stagger seen is
; the drinks it takes to stagger; drinks and staggers both seen are the one drinking, so the
; larger count stands for it.
(define-func what-sobriety (?drinker)
  (bind (max (alcoholic-drinks-within-lookback ?drinker)
             (* (drunken-staggers-within-lookback ?drinker)
                (/ (staggering_intoxication) (intoxication-per-drink))))
        ?drinks)
  (bind (/ ?drinks (max 1.0 (nights-slept-within-lookback))) ?rate)
  (clamp (- 1.0 (/ ?rate (heavy_drinks_per_day))) 0.0 1.0))
