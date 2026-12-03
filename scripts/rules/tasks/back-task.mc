; ----------------------------------------------------------------------------
; back ?org - the investment task: the clerk calls at his firm (the investment driver,
; business-driver.mc, proposes it) and seals {@self backed-by ?org} there.
; ----------------------------------------------------------------------------

(task {@self back ?org}:?back
  (exclusive-group pursuit)
  (belief-timeout 15 min)
  (tar [k org] @object)
  (role ?wp {?org workplace ?wp}
    (and
      (try
        (when (not (within-space @self ?wp)))
        (effects (maintain-proposal {@self enter-room ?wp})))
      (try
        (when (within-space @self ?wp))
        (effects
          (begin-belief {@self backed-by ?org})
          (set-outcome ?back /succ))))))
