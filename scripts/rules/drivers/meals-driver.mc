; ----------------------------------------------------------------------------
; meals - the drivers of the UNIFIED eat aspect: the meal desires, the at-home idle yield,
; and the starvation-tail desires.
;
; ONE task serves every routine meal: {@self eat <meal> <place>} (tasks/eat-task.mc) - a
; desire proposes it in its window, and the task walks to the <place> and eats there.
;
; UTILITY IS PROXIMITY TO THE MEALTIME, NEVER HUNGER (ruling 10): each desire is
; eligible only inside its believed window. Hunger is pure physiology - it
; accrues at the completion seam (sleep included - you rise hungry) and each
; meal reduces it - and enters the aspect only as the ELIGIBILITY gate
; (> hunger 0.25): just-fed NPCs skip the next window (the once-per-window dedup).
;
; FOOD KNOWLEDGE IS PER-MIND (the no-omniscience rule): every stock gate reads
; the asker's OWN belief about the home larder PILE via (believed-home-food-count
; <home>) - the count it has perceived on the kitchen food pile, never a world
; scan - and the supper consume decrements that pile. Keep the count read LAST in
; each (when) so the belief walk only runs on otherwise-eligible NPCs.
;
; THREE MEALS (ruling 13):
;   breakfast  - at home, 30 min, come-as-you-rise. Utility 82 - a
;                shade over the work aspect so the commuter eats before leaving.
;   lunch      - one meal-kind, two places: at the workplace at midday (util 85,
;                the co-worker channel) OR at home in the home's lunch (util 76).
;   supper     - the FAMILY table, 60 min. Utility 78: under work's 80, over
;                leisure. A home's meals are occasions held there, each due from its
;                lead to its tail (funcs/meals.mc, tables/household-meals.mc). When the
;                diner KNOWS of no food at home + wealth permits, EATING OUT
;                mints the same supper goal at a pub / restaurant instead
;                (util 70) - the venue kitchen is abstract (no prop consumed).
; ----------------------------------------------------------------------------

; ============================ the unified eat aspect ==========================
; Every routine meal is ONE task {@self eat <meal> <place>}: a desire proposes it in its
; window, and the task walks to the <place> and eats there. The ended act-belief IS the meal
; memory (target = the meal occasion, aux = the place); there is no separate dine record.


; ---- the meal desires (propose {@self eat <meal> <place>}) -------------

; The hours since a meal of a kind within which he does not have another.
(define-const k-ate-lately-hours 3)

; BREAKFAST - at home: you breakfast in the house you slept in or not at all.
(driver want-breakfast-driver
  (belief {@self satiety hungry|famished}
    (role ?home {@self home ?home}
                (spatial @self unit ?home)
      (role ?breakfast ^breakfast {?breakfast venue ?home} {?breakfast held-on ?held-on}
        (when (meal-due ?breakfast ?held-on))
        (bind ?last-breakfast (last-of <{@self eat breakfast ? /succ /ever}>:@o))
        (when (not (ate-lately ?last-breakfast)))
        (belief (> (believed-home-food-count ?home) 0))
        (declare-utility (meal-utility-band) default)
        (effects
          (maintain-proposal {@self eat breakfast ?home}
            /(activity (meal-at breakfast ?home))
            /(cost (meal-cost breakfast ?home))
            /(feasible (eat-affordable breakfast ?home))))))))

; LUNCH at the workplace - the CO-WORKER channel (eat where you stand at midday).
(driver want-lunch-work-driver
  (belief {@self satiety hungry|famished}
    (role ?job {@self job ?job}
      (role ?org {?job org ?org}           ; produced-restricted: ?org threaded off ?job
        (role ?wp {?org workplace ?wp}
                  (within-space @self ?wp)                        ; residual gate, re-checked at the when-seam
          (when (hours 12 14))
          (bind ?last-lunch (last-of <{@self eat lunch ? /succ /ever}>:@o))
          (when (not (ate-lately ?last-lunch)))
          (belief (substantial (stowed-portion)))
          (declare-utility (meal-utility-band) default)
          (effects
            (maintain-proposal {@self eat lunch ?wp}
              /(activity (meal-at lunch ?wp))
              /(cost (meal-cost lunch ?wp))
              /(feasible (eat-affordable lunch ?wp)))))))))

; LUNCH at home - the jobless / housewife / child midday meal, in the home's lunch.
(driver want-lunch-home-driver
  (belief {@self satiety hungry|famished}
    (role ?home {@self home ?home}
                (spatial @self unit ?home)
      (role ?lunch ^lunch {?lunch venue ?home} {?lunch held-on ?held-on}
        (when (meal-due ?lunch ?held-on))
        (bind ?last-lunch (last-of <{@self eat lunch ? /succ /ever}>:@o))
        (when (not (ate-lately ?last-lunch)))
        (belief (> (believed-home-food-count ?home) 0))
        (declare-utility (meal-utility-band) default)
        (effects
          (maintain-proposal {@self eat lunch ?home}
            /(activity (meal-at lunch ?home))
            /(cost (meal-cost lunch ?home))
            /(feasible (eat-affordable lunch ?home))))))))

; SUPPER at home - the FAMILY table, due from its lead so eat-go's travel lands the household
; home by the cook's hour.
(driver want-supper-driver
  (belief {@self satiety hungry|famished}
    (role ?home {@self home ?home}
      (role ?supper ^supper {?supper venue ?home} {?supper held-on ?held-on}
        (when (meal-due ?supper ?held-on))
        (bind ?last-supper (last-of <{@self eat supper ? /succ /ever}>:@o))
        (when (not (ate-lately ?last-supper)))
        (belief (> (believed-home-food-count ?home) 0))
        (declare-utility (meal-utility-band) default)
        (effects
          (maintain-proposal {@self eat supper ?home}
            /(activity (meal-at supper ?home))
            /(cost (meal-cost supper ?home))
            /(feasible (eat-affordable supper ?home))))))))

; PER-MEANS cost: a supper BOUGHT OUT differs from the free table not in the hunger it serves but
; in its own means-profile - it costs COIN, and a carrying-cash-pile too light cannot buy it
; (eat-affordable). The cost is the meal's buy-price marked up by the venue ((price ?meal ?place))
; through (money-cost-util) to the felt utility of the diner's marginal value of money. Only a
; BOUGHT-OUT meal is charged; a home / workplace meal is eaten from one's own larder. How sociable
; he is, the meal's company, is the act's own utility (act-utility).
(define-func (meal-cost ?meal ?place)
  (any /most-substantial {@self carrying-cash-pile.count ?coins=0})
  (money-cost-util ?coins (flip (eat-dining-out ?place) (price ?meal ?place) 0)))

; @self ate ?meal within a meal's window: he has had it, whatever his stomach tells him yet.
(define-func (ate-lately ?eat)
  (and (is-belief ?eat) (< (+ /float (elapsed /minutes ?eat) 0.0) (* /float k-minutes-per-hour k-ate-lately-hours))))

; EATING OUT - no food at home (as the diner KNOWS) in the supper window and
; the cash he carries pays for it: a pub supper (lower/middle), a restaurant one (upper). The
; venue is the eat place; eat-go walks there. It never competes with the home
; supper, whose stock gate is this one's negation.
(driver want-eat-out-pub-driver
  ; class gate = CACHED self-gate filter (the belief form, not the live conjunct).
  (belief {@self satiety hungry|famished}
              -{@self class-situation upper}
    (role ?home {@self home ?home}
      (role ?supper ^supper {?supper venue ?home} {?supper held-on ?held-on}
        (role ?venue ^pub-building (select (score (near @self ?venue)) (policy roulette unknown-last))
          (when (meal-due ?supper ?held-on))
          (bind ?last-supper (last-of <{@self eat supper ? /succ /ever}>:@o))
          (when (not (ate-lately ?last-supper)))
          (belief (eat-affordable supper ?venue)
                  (= (believed-home-food-count ?home) 0))
          (declare-utility (meal-utility-band) default)
          (effects
            (maintain-proposal {@self eat supper ?venue}
              /(activity (meal-at supper ?venue))
              /(cost (meal-cost supper ?venue))
              /(feasible (eat-affordable supper ?venue)))))))))

(driver want-eat-out-restaurant-driver
  ; upper-class only - the CACHED self-gate skips the majority (and the
  ; larder belief-fold below) with zero eval.
  (belief {@self satiety hungry|famished}
              {@self class-situation upper}
    (role ?home {@self home ?home}
      (role ?supper ^supper {?supper venue ?home} {?supper held-on ?held-on}
        (role ?venue ^restaurant-building (select (score (near @self ?venue)) (policy roulette unknown-last))
          (when (meal-due ?supper ?held-on))
          (bind ?last-supper (last-of <{@self eat supper ? /succ /ever}>:@o))
          (when (not (ate-lately ?last-supper)))
          (belief (eat-affordable supper ?venue)
                  (= (believed-home-food-count ?home) 0))
          (declare-utility (meal-utility-band) default)
          (effects
            (maintain-proposal {@self eat supper ?venue}
              /(activity (meal-at supper ?venue))
              /(cost (meal-cost supper ?venue))
              /(feasible (eat-affordable supper ?venue)))))))))

; (PROVISIONING - the cook keeping the kitchen larder stocked - lives in
; drivers/provisioning-driver.mc; the general carry-to-a-place chain in
; tasks/carry-home-task.mc. Meals only EAT here.)

; (EATING OUT is folded into the unified eat aspect above: want-eat-out-pub /
; want-eat-out-restaurant propose {@self eat supper <venue>}, and the eat task walks
; there and runs the meal - no venue prop consumed.)

; (meal-tail ?meal) - the hours after ?meal ends a member come late may still eat it.
(define-func (meal-tail ?meal)
  (bind ?mt-tail 0)
  (for-each-row household-meals /(meal ?mt-kind) /(tail ?mt-each)
    (if (is-a ?meal ?mt-kind)
        (then (bind ?mt-tail ?mt-each) (break))))
  ?mt-tail)

; (meal-due ?meal ?held-on) - ?meal, held on ?held-on, is to be eaten now.
(define-func (meal-due ?meal ?held-on)
  (due ?held-on (meal-lead ?meal) (meal-tail ?meal)))
