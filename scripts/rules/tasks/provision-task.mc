; ----------------------------------------------------------------------------
; provision ?shop - go to the shop he knows sells provisions and buy a basket there
; (PROVISION). The basket's size is decided here (the larder's shortfall, what is already in
; hand, what he can carry) and rides the act: the counter-stop does no counting.
; ----------------------------------------------------------------------------

(task {@self provision ?shop}:?provision
  (belief-timeout 2 h)
  (tar [k shop] @object)
  (role ?household [k household] {@self member-of ?household} <what-cooked-for-household @self>
  (role ?home {@self home ?home}
              (spatial ?home room [k kitchen]): ?kitchen
    (and
      (try
        (belief (not (spatial @self building ?shop))
          (when (> (provision-basket ?kitchen) 0))
          (effects (maintain-proposal {@self enter-building ?shop}))))
      (try
        (belief (spatial @self building ?shop)
          (when (and (provision-basket ?kitchen): ?cap
                     (> ?cap 0)))
          (effects (maintain-proposal {@self PROVISION ?cap}))))
      (try
        (belief {@self PROVISION ? /succ /caused_by ?provision}
          (effects (set-outcome ?provision /succ))))))))
