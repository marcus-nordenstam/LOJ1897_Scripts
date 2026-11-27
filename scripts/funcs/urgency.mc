; The curves a (declare-urgency ..) reads how pressing its act is through: each takes the instant the
; act is due and is 1 at it, and the proposer plugs whatever it sees fit into the rest.

(include "../macros/physiology-macros.mc")

(define-func urgency-hours-until (?due)
  (/ (until /minutes /float ?due) (minutes_per_hour)))

(define-func urgency-hyperbolic (?due ?k ?p)
  (/ 1.0 (pow (+ 1.0 (* ?k (urgency-hours-until ?due))) ?p)))

(define-func urgency-ramp (?due ?lead-hours ?floor)
  (bind (urgency-hours-until ?due) ?hours-until)
  (cond (case (<= ?hours-until 0.0) 1.0)
        (case (>= ?hours-until ?lead-hours) ?floor)
        (else (+ ?floor (* (- 1.0 ?floor) (- 1.0 (/ ?hours-until ?lead-hours)))))))

(define-func urgency-overdue (?due ?k)
  (cond (case (> ?due (time seconds)) 1.0)
        (else (+ 1.0 (* ?k (/ (elapsed /minutes /float ?due) (minutes_per_hour)))))))
