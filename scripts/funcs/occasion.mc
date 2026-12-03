
(define-func date-is-today (?d)
  (eq ?d (time date)))

(define-func date-before-today (?d)
  (year (time date)): ?dbt-year
  (month (time date)): ?dbt-month
  (or (< (year ?d) ?dbt-year)
      (and (= (year ?d) ?dbt-year)
           (or (< (month ?d) ?dbt-month)
               (and (= (month ?d) ?dbt-month)
                    (< (day ?d) (day (time date))))))))

; (occasion-held-on ?date ?from ?to) - the hours of ?date from hour ?from until hour ?to, an
; occasion's held-on.
(define-func occasion-held-on (?date ?from ?to)
  (between (clock-interval ?date (clock ?from 0) 0) (clock-interval ?date (clock (- ?to 1) 59) 0)))

; (held-on-start ?held-on) - the first second of a one-off occasion's held-on.
(define-func held-on-start (?held-on)
  (next-start ?held-on (day-interval ?held-on)))

; (held-today ?held-on) / (held-before-today ?held-on) / (held-after-today ?held-on) - the day a
; one-off occasion is held on, against today.
(define-func held-today (?held-on)
  (date-is-today (date (held-on-start ?held-on))))

; The day an occasion planned ?months ahead is held: the first day the run lives at or after the
; occasion day of that month.
(define-func occasion-date-ahead (?months)
  (+ (time month) ?months): ?month
  (next-lived-date (cond (case (> ?month 12) (create-date (+ (time year) 1) (- ?month 12) k-occasion-day))
                         (else (create-date (time year) ?month k-occasion-day)))))

(define-const k-occasion-day 15)      ; the day of its month an occasion is set for, before the next lived day
