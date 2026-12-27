; ----------------------------------------------------------------------------
; set-mealtimes ?household - say aloud at home when its meals are held, so the household hears and adopts
; the hours its cook decided (thinks/settle-mealtimes-think.mc). Proposed by the set-mealtimes driver
; (drivers/household-driver.mc).
; ----------------------------------------------------------------------------

(task {@self set-mealtimes ?household}:?set-mealtimes
  (belief-timeout 5 min)
  (tar ^household)
  (role ?home {@self home ?home}
    (and
      (try
        (belief -{@self SAY (msg {^breakfast held-on ?} {^lunch held-on ?} {^supper held-on ?}) _ /succ /(caused-by ?set-mealtimes)}
          (effects
            (o <occasion-at breakfast ?home>): ?breakfast
            (o <occasion-at lunch ?home>): ?lunch
            (o <occasion-at supper ?home>): ?supper
            (bind ?breakfast-hours (meal-hours breakfast))
            (bind ?lunch-hours (meal-hours lunch))
            (bind ?supper-hours (meal-hours supper))
            (maintain-intent {@self intent {@self SAY (msg /utterable {?breakfast held-on ?breakfast-hours}
                                                          {?lunch held-on ?lunch-hours}
                                                          {?supper held-on ?supper-hours}) _}}))))
      (try
        (belief {@self SAY (msg {^breakfast held-on ?} {^lunch held-on ?} {^supper held-on ?}) _ /succ /(caused-by ?set-mealtimes)}
          (effects (set-outcome ?set-mealtimes /succ)))))))
