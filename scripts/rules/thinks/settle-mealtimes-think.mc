; ----------------------------------------------------------------------------
; settle-mealtimes - the one who cooks for the household decides when its meals are held, and so knows
; it, told or not: each meal an occasion held at the home on the hours tables/household-meals.mc gives
; it. The rulebook names him by this rule as the one who would know (who-could-know). Telling the
; household is the set-mealtimes task's (tasks/set-mealtimes-task.mc).
; ----------------------------------------------------------------------------

(think settle-mealtimes
  (role ?household ^household {?household cook @self}
    (role ?home {@self home ?home}
      (and
        (try
          (role -?supper ^supper {?supper venue ?home} {?supper held-on ?})
          (effects
            (o <occasion-at breakfast ?home>)
            (o <occasion-at lunch ?home>)
            (o <occasion-at supper ?home>)))
        (try
          (role ?meal ^meal {?meal venue ?home}
            (belief -{?meal held-on ?}
                    (substantial (meal-hours (kind ?meal)))
              (effects (begin-belief {?meal held-on (meal-hours (kind ?meal))})))))))))
