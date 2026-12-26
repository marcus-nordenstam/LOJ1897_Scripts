; ----------------------------------------------------------------------------
; feast-driver - a hungry man bound to attend an occasion that is on, held where he knows food is kept -
; a wedding's feast in the house it is held in - eats there when a meal's hour comes (meal-of-hour)
; rather than going home for it, the meal at home never outbidding it: the meal of the hour at the
; venue (tasks/eat-task.mc), a part of the occasion, which allows a meal (ontology/concepts.mon),
; until he eats at its table, whose meal is started within it (make-meal, funcs/table-meals.mc). A household's own meal at its home's table is the meal
; drivers' (drivers/meals-driver.mc).
; ----------------------------------------------------------------------------

(driver want-feast-driver
  (belief {@self satiety hungry|famished}
    (role ?occ {?occ held-on ?held-on} <obliged-to-attend @self ?occ ?>
      (belief (not (is-a ?occ meal)))
      (when (due ?held-on 0 0))
      (when (meal-of-hour): ?meal)
      (bind (last-of <{@self eat ?meal ? /succ /ever}>:@o) ?last-eaten)
      (when (not (ate-lately ?last-eaten)))
      (belief (> (believed-pile-count (meal-larder-room (occasion-place-of ?occ)) food) 0))
      (declare-utility (meal-utility-band) always-pick)
      (effects (maintain-proposal {@self eat (meal-of-hour) (occasion-place-of ?occ)}
                                   /(activity (meal-at (meal-of-hour) (occasion-place-of ?occ))))))))

; (meal-of-hour) - the kind of meal whose hours are on now, or not long over (household-meals); @nothing
; between meals.
(define-func meal-of-hour ()
  (bind @nothing ?moh-meal)
  (for-each-row household-meals /(meal ?moh-kind) /(held-on ?moh-held-on) /(tail ?moh-tail)
    (if (due ?moh-held-on 0 ?moh-tail)
        (then (bind ?moh-kind ?moh-meal) (break))))
  ?moh-meal)
