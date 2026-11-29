(include "../macros/occasion-macros.mc")

(define-func date-is-today (?d)
  (eq ?d (time date)))

(define-func date-before-today (?d)
  (or (< (year ?d) (year (time date)))
      (and (= (year ?d) (year (time date)))
           (or (< (month ?d) (month (time date)))
               (and (= (month ?d) (month (time date)))
                    (< (day ?d) (day (time date))))))))

(define-func date-after-today (?d)
  (not (or (date-is-today ?d) (date-before-today ?d))))

; (occasion-held-on ?date ?from ?to) - the hours of ?date from hour ?from until hour ?to, an
; occasion's held-on.
(define-func occasion-held-on (?date ?from ?to)
  (between (clock-interval ?date (clock ?from 0) 0) (clock-interval ?date (clock (- ?to 1) 59) 0)))

; (held-on-start ?held-on) / (held-on-end ?held-on) - the first and the last second of a one-off
; occasion's held-on.
(define-func held-on-start (?held-on)
  (next-start ?held-on (day-interval ?held-on)))
(define-func held-on-end (?held-on)
  (next-end ?held-on (day-interval ?held-on)))

; (held-on-start-hour ?held-on) / (held-on-end-hour ?held-on) - the hour it begins, and the hour
; after its last minute.
(define-func held-on-start-hour (?held-on)
  (hour (held-on-start ?held-on)))
(define-func held-on-end-hour (?held-on)
  (+ (hour (held-on-end ?held-on)) 1))

; (held-today ?held-on) / (held-before-today ?held-on) / (held-after-today ?held-on) - the day a
; one-off occasion is held on, against today.
(define-func held-today (?held-on)
  (date-is-today (date (held-on-start ?held-on))))
(define-func held-before-today (?held-on)
  (date-before-today (date (held-on-start ?held-on))))
(define-func held-after-today (?held-on)
  (date-after-today (date (held-on-start ?held-on))))

; (held-over ?held-on) - a one-off occasion's held-on is past.
(define-func held-over (?held-on)
  (> (time seconds) (held-on-end ?held-on)))

; The day an occasion planned ?months ahead is held: the first day the run lives at or after the
; occasion day of that month.
(define-func occasion-date-ahead (?months)
  (+ (time month) ?months): ?month
  (next-lived-date (cond (case (> ?month 12) (create-date (+ (time year) 1) (- ?month 12) (occasion-day)))
                         (else (create-date (time year) ?month (occasion-day))))))

; Wake at the window's opening, so an attendee busy elsewhere gets the chance to set out: on the hour
; itself, whatever second it is asked, so asking again books the one alarm.
(define-func set-occasion-alarm (?start)
  (set-think-alarm (- (+ (time seconds)
                         (seconds (minutes-until-hour (- ?start (attend-prep-lead))) min))
                      (time second))))

; A guest's base willingness scaled by warmth toward the host: hostile 0.6x .. warm 1.4x.
(define-func attend-guest-scaled (?occ)
  (any {?occ host ?host})
  (* (attend-guest-base)
     (+ 1.0 (* 0.2 (stance-band ?host warmth)))))

; The day the bride sets for her wedding: the day her family set while it is still to come, else
; the first lived day the wedding lead allows.
(define-func wedding-date ()
  (bind (any {@self wedding-day ?}) ?set-day)
  (cond (case (and (is-belief ?set-day) (not (date-before-today ?set-day.target))) ?set-day.target)
        (else (occasion-date-ahead (wedding-lead-months)))))


; (occasion-held-here-today) - an occasion @self knows held today in the building he is in, or
; @nothing.
(define-func occasion-held-here-today ()
  (bind @nothing ?ohh-occasion)
  (for-each ?ohh-venue (every {[k occasion] venue (spatial @self building)})
    (bind ?ohh-venue.subject ?ohh-each)
    (for-each ?ohh-held (every {?ohh-each held-on ?})
      (if (held-today ?ohh-held.target)
          (then (bind ?ohh-each ?ohh-occasion)))))
  ?ohh-occasion)
