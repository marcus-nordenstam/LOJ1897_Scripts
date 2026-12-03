; ----------------------------------------------------------------------------
; RECEIVE ?giver - keep his eyes on ?giver, ready to take what he holds out. While it runs his body
; says it on ?giver's public bb: `receiving` @self. It stands until its proposer withdraws it, and
; however it ends it clears it: a giver who sees it gone knows the receiving is over.
; ----------------------------------------------------------------------------

(action {@self RECEIVE ?giver}:?RECEIVE
  (belief-timeout 1 min)
  (motor eyes-motor)
  (tar [k human] @object)
  (duration procedural)
  (presentation
    (preroll 0.0) (in 0.2) (out 0.2))
  (init
    (bb-public-write ?giver bbk-receiving @self))
  (cease
    (bb-public-clear ?giver bbk-receiving)))
