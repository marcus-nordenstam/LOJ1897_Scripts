; ----------------------------------------------------------------------------
; open-till ?shop - start the shop's till: an empty coin pile counted off the keeper's
; carrying-cash-pile and set down at one end of the counter, the end against the wall. Buyers pay
; into it.
; ----------------------------------------------------------------------------

(task {@self open-till ?shop}:?open-till
  (belief-timeout 10 min)
  (tar [k shop] @object)
  (and
    (sequence
      (stage
        (effects
          (if (unsubstantial (coin-pile-in-hand @self))
              (then (maintain-proposal {@self unpocket-coins 0})))))

      (stage
        (bind (coin-pile-in-hand @self) ?till)
        (bind (flip (substantial ?till) (claim (till-spot ?till (spatial @self space)) ?till) @fail) ?spot)
        (effects (maintain-proposal {@self put ?till ?spot}))))
    (try
      (belief {@self /succ put ? ? /caused_by ?open-till}
        (effects (set-outcome ?open-till /succ))))))
