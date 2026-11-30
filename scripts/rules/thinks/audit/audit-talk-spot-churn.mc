; A man's place in a talk is taken in a few walks: one taking it over and over walks round a man who is
; placing himself too, or onto a spot that files him outside the room he talks in.

(include "../../../macros/tunables.mc")

(audit audit-talk-spot-churn
  (belief {@self take-talk-spot ?talk}:?take-talk-spot
    (bind (+ (count (every {@self go-to ? ? /ever /caused_by ?take-talk-spot}))
             (count (every {@self enter-room ? /ever /caused_by ?take-talk-spot})))
          ?moves)
    (when (> ?moves (k-talk-spot-max-moves)))
    (effects
      (debug-print "talk spot: @self walked ?moves times to take his place in ?talk")
      (expect @false "talk spot: a man walked over and over to take his place in a talk"))))
