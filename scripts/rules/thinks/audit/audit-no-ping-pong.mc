; talk-invariant I7 - two men hail each other once or twice an hour at most: four hails between one pair
; within the hour is a back and forth with a root cause. Every refusal answers a hail, so the hails count
; the refusals too. Counted in each mind from his own acts: his hails of the other, and his answers to
; the other's hails of him.

(define-const k-ping-pong-count 4)

; (begun-lately ?acts) - how many of the acts ?acts began within the last hour.
(define-func begun-lately (?acts)
  (bind 0 ?lately)
  (for-each ?act ?acts
    (if (<= (seconds-between (time seconds) (start-time ?act)) k-talks-lately-seconds)
        (then (bind (+ ?lately 1) ?lately))))
  ?lately)

; (hails-with-lately ?partner) - the hails between @self and ?partner begun within the last hour.
(define-func hails-with-lately (?partner)
  (bind (time seconds) ?now)
  (bind (- ?now (seconds k-talks-lately-seconds s)) ?since)
  (+ (begun-lately (every {@self hail ?partner /(during ?since ?now)}))
     (begun-lately (every {@self take-up ?partner /(during ?since ?now)}))
     (begun-lately (every {@self turn-down ?partner ? /(during ?since ?now)}))))

(audit audit-no-ping-pong
  (on-begin {@self hail ?partner}:?hail)
  (belief (>= (hails-with-lately ?partner) k-ping-pong-count))
  (effects
    (bind (hails-with-lately ?partner) ?hails)
    (debug-print "talk-invariant I7 NO-PING-PONG: @self hails ?partner, ?hails hails between them within the hour")
    (expect @false "talk-invariant I7 NO-PING-PONG: a pair hailed each other four times within an hour")))
