; ----------------------------------------------------------------------------
; receive ?giver - be given something by ?giver, who holds it out (PRESENT: `receive-from` and
; `giving` on @self's public bb). @self answers with RECEIVE for as long as he is at it, comes
; within ?giver's reach, waits facing him and takes the thing, setting down what his right hand
; holds when both are full; coins taken go into the carrying-cash-pile. Once ?giver's signal is
; gone before @self got it, the giving was called off.
; ----------------------------------------------------------------------------

(task {@self receive ?giver}:?receive
  (belief-timeout 5 min)
  (tar [k human] @object)
  (lint-waive try-rungs-not-exclusive)
  (and
    (try
      (effects (maintain-proposal {@self RECEIVE ?giver})))
    (try
      (when (and (alive ?giver)
                 (not (spatial @self can-reach ?giver))))
      (effects (maintain-proposal {@self go-to ?giver})))
    (try
      (when (spatial @self can-reach ?giver))
      (effects (maintain-proposal {@self AWAIT ?giver})))
    (try
      (role ?held [k physical-object] (= (spatial ?held gripped-by) (spatial @self right-hand))
        (when (and (spatial @self can-reach ?giver)
                   (bb-public-read @self giving): ?thing
                   (!= (spatial ?thing held-by) @self)
                   (not (is-object (free-hand)))))
        (when (poll (claim (set-down-spot ?held (spatial @self space)) ?held): ?spot))
        (effects (maintain-proposal {@self put ?held ?spot}))))
    (try
      (when (and (spatial @self can-reach ?giver)
                 (bb-public-read @self giving): ?thing
                 (!= (spatial ?thing held-by) @self)
                 (is-object (free-hand))))
      (effects (maintain-proposal {@self take ?thing})))
    (try
      (when (and (bb-public-read @self giving): ?thing
                 (= (spatial ?thing held-by) @self)
                 {?thing content-kind [k coin]}
                 -{@self pocket-coins ?thing /succ /caused_by ?receive}))
      (effects (maintain-proposal {@self pocket-coins ?thing})))
    (try
      (belief {@self pocket-coins ? /succ /caused_by ?receive}
        (effects (set-outcome ?receive /succ))))
    (try
      (when (and (bb-public-read @self giving): ?thing
                 (= (spatial ?thing held-by) @self)
                 -{?thing content-kind [k coin]}))
      (effects (set-outcome ?receive /succ)))
    (sequence
      (stage
        (when (bb-public-any @self receive-from ?giver)))
      (stage
        (when (bb-public-none @self receive-from ?giver))
        (effects (set-outcome ?receive /fail))))
    (try
      (when (not (alive ?giver)))
      (effects (set-outcome ?receive /fail)))))
