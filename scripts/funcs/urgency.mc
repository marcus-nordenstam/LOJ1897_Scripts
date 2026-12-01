; The curves a (declare-urgency ..) reads how pressing its act is through: each takes the instant the
; act is due and is 1 at it, and the proposer plugs whatever it sees fit into the rest.

(define-func urgency-overdue (?due ?k)
  (cond (case (> ?due (time seconds)) 1.0)
        (else (+ 1.0 (* ?k (/ (elapsed /minutes /float ?due) k-minutes-per-hour))))))
