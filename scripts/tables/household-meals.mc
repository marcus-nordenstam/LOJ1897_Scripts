; ----------------------------------------------------------------------------
; household_meals - the meals a household keeps at home and the hours its cook sets for each
; (tasks/set-mealtimes-task.mc): one {<meal> venue <home>} and {<meal> held-on <weekly interval>}
; per row, the meal an occasion of its kind.
;
;   meal    - the kind of meal.
;   held-on - a weekly interval, every day, from its first clock until its second.
;   lead    - the hours before it starts a member makes for home to be at it.
;   tail    - the hours after it ends a member come late may still eat it.
;   table   - whether the household keeps its table over it (drivers/household-table-driver.mc).
; ----------------------------------------------------------------------------

(define-table household_meals
  (fields meal held-on lead tail table)
  (record [k breakfast] (weekly [[k sunday] [k monday] [k tuesday] [k wednesday] [k thursday] [k friday] [k saturday]] #6:00 #7:00) 0 2 @true)
  (record [k lunch] (weekly [[k sunday] [k monday] [k tuesday] [k wednesday] [k thursday] [k friday] [k saturday]] #12:00 #13:00) 0 1 @false)
  (record [k supper] (weekly [[k sunday] [k monday] [k tuesday] [k wednesday] [k thursday] [k friday] [k saturday]] #18:00 #19:00) 1 1 @true))
