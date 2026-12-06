; ----------------------------------------------------------------------------
; linger (think) - a man who has eaten at a table is in no hurry to rise from it: sated, he lingers on
; at the meal he ate at, its DINER ({@self take-part <meal> diner}), for up to k-linger-minutes after
; his last bite, as diners sit on over their plates and talk. While he lingers he takes part in the
; meal (dines-at, funcs/table-meals.mc), so a talk begun then at the table is started within it, and
; his attending keeps him there (drivers/linger-driver.mc). It ends when the time is up or he is
; hungry again; anything he wants more takes him from the table, and out of the meal.
; ----------------------------------------------------------------------------

(think linger
  (belief {@self satiety [k sated]}:?satiety
    (belief ?eat {@self eat ? ? /succ /past /most_recent}:?eat
      (bind (meal-at ?eat.target ?eat.auxiliary) ?meal)
      (when (is-object ?meal)
            (is-table-meal ?meal)
            (poll (lingers-after ?eat)))
      (effects
        (set-think-alarm (linger-end ?eat))
        (take-role ?meal [k diner]))
      (cease (leave-role ?meal [k diner])))))

; (linger-end ?eat) - the instant @self's lingering at the meal his ended ?eat was ends.
(define-func linger-end (?eat)
  (+ (end-time ?eat) (seconds k-linger-minutes min)))

; (lingers-after ?eat) - @self ate ?eat, ended, no longer ago than he lingers at a meal.
(define-func lingers-after (?eat)
  (< (time seconds) (linger-end ?eat)))

; How long a sated man sits on at the table after his last bite, at most.
(define-const k-linger-minutes 30)
