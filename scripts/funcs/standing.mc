; ----------------------------------------------------------------------------
; standing - how @self comes to regard a man he knows by who he IS, felt when he meets him and
; whenever what he knows of him changes (rules/reflexes/standing-reflex.mc).
;
; His conduct against @self's own standard, his class against @self's, a fortune above @self's
; own (envy), and the company he keeps (the friends of those @self dislikes). Between adults
; @self's orientation admits and who are not kin, his mate value - looks and standing, weighed
; by @self's sex, less the years between them - draws @self (attraction, and the longing that
; is its felt surface).
; ----------------------------------------------------------------------------

; How much each banded kind of conduct weighs on esteem, warmth and trust.
(define-table conduct_stance (fields dim esteem warmth trust)
  (record honesty  0.25 0.10 0.40)
  (record piety    0.30 0.15 0.05)
  (record sobriety 0.20 0.10 0.10))

; What draws a man or a woman in another: looks and standing.
(define-table mate_value_weights (fields gender looks status)
  (record [k male]   0.70 0.20)
  (record [k female] 0.35 0.55))

; Which sex an orientation is drawn to.
(define-table orientation_draw (fields orient same-sex opposite-sex)
  (record [k hetero] 0 1)
  (record [k homo]   1 0)
  (record [k bi]     1 1))
