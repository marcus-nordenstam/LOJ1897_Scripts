; (month-number ?instant) - the calendar month of ?instant as one count, later months higher; @unknown for @nothing.
(define-func (month-number ?instant)
  (flip (substantial ?instant)
        (+ (* 12 (year ?instant)) (month ?instant))
        @unknown))

; (months-since ?learned) - the calendar months since the instant ?learned, 0 for @nothing.
(define-func (months-since ?learned)
  (flip (substantial ?learned)
        (max 0 (- (month-number (time date)) (month-number ?learned)))
        0))
