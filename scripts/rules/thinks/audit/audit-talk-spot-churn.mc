; A man's place in a talk is taken in a few walks: one taking it over and over walks round a man who is
; placing himself too, or onto a spot that files him outside the room he talks in.


(audit audit-talk-spot-churn
  (on-end {@self attend-talk ?talk}:?attend-talk)
  (bind (+ (count (every {@self go-to ? ? /ever /(caused-by ?attend-talk)}))
           (count (every {@self enter-room ? /ever /(caused-by ?attend-talk)})))
        ?moves)
  (belief (> ?moves k-talk-spot-max-moves))
  (effects
    (debug-print "talk spot: @self walked ?moves times to take his place in ?talk")
    (expect @false "talk spot: a man walked over and over to take his place in a talk")))

(define-const k-talk-spot-max-moves 4)
