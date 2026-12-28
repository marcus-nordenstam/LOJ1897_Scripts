; ----------------------------------------------------------------------------
; back ?org - the investment task: the clerk calls at his firm (the investment driver,
; business-driver.mc, proposes it) and seals {@self backed-by ?org} there.
; ----------------------------------------------------------------------------

(task {@self back ?org}:?back
  (try-again-after 10 min)
  (belief-timeout 15 min)
  (tar ^org)
  (role ?wp {?org workplace ?wp}
    (and
      (try
        (belief (not (within-space @self ?wp)))
        (effects (maintain-proposal {@self enter-room ?wp})))
      (try
        (belief (within-space @self ?wp))
        (effects
          (begin-belief {@self backed-by ?org})
          (set-outcome ?back /succ))))))
