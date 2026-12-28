; ----------------------------------------------------------------------------
; take-stock ?shop - go to the shop and take stock at the counter (STOCKTAKE).
; ----------------------------------------------------------------------------

(task {@self take-stock ?shop}:?take-stock
  (belief-timeout 1 h)
  (construed-act toil-act)
  (tar ^shop)
  (and
    (try
      (belief (not (spatial @self building ?shop))
        (effects (maintain-proposal {@self enter-building ?shop}))))
    (try
      (belief (spatial @self building ?shop)
        (effects (maintain-proposal {@self STOCKTAKE}))))))
