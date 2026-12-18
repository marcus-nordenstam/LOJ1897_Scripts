; ----------------------------------------------------------------------------
; wonder-mealtimes - a resident who does not know when his home's supper is held, and does not cook
; for the household, wonders when the supper held at his home is - the supper is the cook's to make,
; his only to learn of - and stops when he learns it, as every answered wonder stops. Mealtime knowledge
; can never be permanently lost while the household has a cook: wondering, he finds it out
; (drivers/want-to-know-driver.mc), and the rulebook names the one who cooks there as the one who
; would know (tasks/set-mealtimes-task.mc).
; ----------------------------------------------------------------------------

(think wonder-mealtimes
  (role ?home {@self home ?home}
    (try
      (role -?supper ^supper {?supper venue ?home} {?supper held-on ?})
      (belief {@self age ?age}
                  -{? cook @self}
                  -{@self wonder {^supper held-on ?}}
        (when (>= ?age 3))
        (effects (begin-belief {@self wonder {(o supper {@o venue ?home}) held-on ?}}))))))
