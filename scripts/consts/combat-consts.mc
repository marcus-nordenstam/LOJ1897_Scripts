; A whiffing attacker is easier to slip: a clean miss posts `whiffed` on the
; attacker (publicly observable), read by the flee roll as a recent-clumsiness bonus.
(define-const k-whiff-ttl-seconds 3600)

; A sustained kill-assault finally tells: a LANDED-but-non-fatal kill blow succumbs
; with this per-blow probability (the bleed-out analogue the dead bleed columns modelled).
(define-const k-blow-succumb-prob 0.25)

; The pain each blow leaves in its victim, 0 none .. 1 agony.
(define-const k-punch-hit-pain 0.6)

(define-const k-punch-graze-pain 0.3)

(define-const k-shot-hit-pain 1.0)

(define-const k-shot-graze-pain 0.8)

(define-const k-strangle-hit-pain 1.0)

(define-const k-strangle-graze-pain 0.5)
