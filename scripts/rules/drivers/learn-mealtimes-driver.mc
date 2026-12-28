; ----------------------------------------------------------------------------
; learn-mealtimes-driver - a hungry man who wonders when his home's supper is held
; (thinks/wonder-mealtimes-think.mc), and knows a man who could tell him, sets out to find it out
; (tasks/find-out-task.mc) as he wants his meal - a need, a crisis once famished (meal-utility-band)
; - the more pressing the longer he has been hungry, so the further he will go to find the man who
; would know. Sated, he finds it out as he finds out any wonder (drivers/want-to-know-driver.mc).
; ----------------------------------------------------------------------------


(driver learn-mealtimes-driver
  (belief ?wonder {@self wonder {^supper held-on ?}}:?wonder
              {@self satiety hungry|famished}:?satiety
    (role ?who (who-could-know ?wonder.target)
               <a-human ?who>
               (would-ask ?who ?wonder.target)
               (initially (could-ask ?who ?wonder.target))
               (select (policy first-match))
      (declare-utility (meal-utility-band) default)
      (declare-urgency (urgency-overdue (start-time ?satiety) k-hunger-urgency-per-hour))
      (effects (maintain-proposal {@self find-out ?wonder.target} /(caused-by ?wonder))))))

; How much more pressing each hour he has been hungry makes what he wants for his meal.
(define-const k-hunger-urgency-per-hour 0.5)
