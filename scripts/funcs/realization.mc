; (months-since-death ?c) - the calendar months since @self learned ?c is dead.
(define-func months-since-death (?c)
  (months-since (learned-at {?c condition dead})))

; (months-since ?learned) - the calendar months since the instant ?learned, 0 for @nothing.
(define-func months-since (?learned)
  (flip (substantial ?learned)
        (max 0 (+ (* 12 (- (year (time date)) (year ?learned)))
                  (- (month (time date)) (month ?learned))))
        0))
