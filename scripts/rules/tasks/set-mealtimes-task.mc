; ----------------------------------------------------------------------------
; set-mealtimes ?household - say when the home's meals are held aloud at home, so the household
; hears and adopts them, then hold them herself: each meal an occasion held at the home on the
; hours tables/household-meals.mc gives it. Proposed by the set-mealtimes driver
; (drivers/household-driver.mc).
; ----------------------------------------------------------------------------

(task {@self set-mealtimes ?household}:?set-mealtimes
  (exclusive-group pursuit)
  (belief-timeout 5 min)
  (tar [k household] @object)
  (role ?home {@self home ?home}
    (and
      (try
        (belief -{@self SAY (msg ? {[k breakfast] held-on ?} {[k lunch] held-on ?} {[k supper] held-on ?}) _ /succ /caused_by ?set-mealtimes}
          (effects
            (o <occasion-at [k breakfast] ?home>): ?breakfast
            (o <occasion-at [k lunch] ?home>): ?lunch
            (o <occasion-at [k supper] ?home>): ?supper
            (bind (meal-hours [k breakfast]) ?breakfast-hours)
            (bind (meal-hours [k lunch]) ?lunch-hours)
            (bind (meal-hours [k supper]) ?supper-hours)
            (maintain-intent {@self intent {@self SAY (msg /utterable [] {?breakfast held-on ?breakfast-hours}
                                                          {?lunch held-on ?lunch-hours}
                                                          {?supper held-on ?supper-hours}) _}}))))
      (try
        (role ?meal [k meal] {?meal venue ?home}
          (belief {@self SAY (msg ? {[k breakfast] held-on ?} {[k lunch] held-on ?} {[k supper] held-on ?}) _ /succ /caused_by ?set-mealtimes}
                  -{?meal held-on ?}
            (effects (begin-belief {?meal held-on (meal-hours (kind ?meal))})))))
      (try
        (belief {@self SAY (msg ? {[k breakfast] held-on ?} {[k lunch] held-on ?} {[k supper] held-on ?}) _ /succ /caused_by ?set-mealtimes}
          (when (meal-known [k supper] ?home))
          (effects (set-outcome ?set-mealtimes /succ)))))))
