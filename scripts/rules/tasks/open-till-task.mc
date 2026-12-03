; ----------------------------------------------------------------------------
; open-till ?shop - start the shop's till: an empty coin pile counted off the keeper's
; carrying-cash-pile and set down at one end of the counter, the end against the wall. Buyers pay
; into it.
; ----------------------------------------------------------------------------

(task {@self open-till ?shop}:?open-till
  (exclusive-group pursuit)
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

; Where a shopkeeper sets the till in ?room: at one end of a counter, the end against the wall.
(define-func till-spot (?till ?room)
  (bind @fail ?spot)
  (for-each ?counter (spatial ?room contents [k counter])
    (find-spot ?till [/on_wall_of ?room] [/near ?counter]): ?wall-spot
    (if (is-spot ?wall-spot)
        (then (bind (find-spot ?till [/on_top_of ?counter] [/near ?wall-spot]) ?spot)
              (if (is-spot ?spot) (then (break))))))
  ?spot)
