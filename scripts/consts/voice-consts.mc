; The voice a man's lines carry (funcs/variation.mc, Merlin docs/nlg/dialogue_nlg.md section 3).

; A trait at or below this is low in his voice, at or above the next high, between them mid.
(define-const k-trait-band-low-max 0.33)
(define-const k-trait-band-high-min 0.67)

; Intoxication at or above this is tipsy in his voice; at or above k-staggering-intoxication drunk.
(define-const k-tipsy-intoxication 0.15)

; The floor under the voice classifiers' composites: one of them always wins.
(define-const k-voice-argmax-floor -100.0)

; The mean a trait deviates from.
(define-const k-trait-mean 0.5)

; How much of a phrase's energy comes back for every line of talk he says or hears, for a man of
; middling openness: with it at 0.25 a phrase is free again four lines after he said it.
(define-const k-phrase-recharge-base 0.25)
; How far his openness slows it: an open man takes longer to come back to a phrase.
(define-const k-phrase-recharge-openness-span 1.0)
