; ----------------------------------------------------------------------------
; EAT ?food ?owner - eat ONE BITE of a food item, a dish, a meal, a fruit: a bite takes k-bite-seconds
; and its share of a meal's hunger relief, and two bites eat any food (k-food-bites, the bites left
; held on it as its bites attr, none yet eaten when it holds none), so the bite that finishes it
; consumes it. The bite is eaten at the act's end: presented, an EAT cut short eats nothing;
; unpresented, the one timestep is the whole act. Never a pile: food kept in one is served out of it
; first (SERVE). His body is charged as he eats (charge-body), so he feels the meal as he eats it, not
; at the next hour. The eat task proposes bite after bite until the food is gone.
;
; It runs on the mouth as well as the body: a man does not talk with his mouth full, so a line waits
; the seconds the bite has left, and is said between two (bites are paced, tasks/eat-task.mc).
; ?food is @consumed: once eaten the memory holds its kind, {@self EAT [k pie]}, what he ate.
; ?owner is the wronged party when the food is STOLEN, 0 when it is his own; a non-zero ?owner
; lands on the crime ledger.
; ----------------------------------------------------------------------------


(action {@self EAT ?food ?owner}:?EAT
  (construed-act sensual-act)
  (tar [k food] @object @consumed)
  (motor body-motor mouth-motor)
  (belief-timeout 30 min)
  (duration (seconds k-bite-seconds s))
  (effects
    (check (spatial @self can-reach ?food /env))
    (if (>= (act-elapsed) (act-length))
        (then
          (bind (attr ?food bites) ?bites)
          (bind (flip (> ?bites 0) ?bites k-food-bites) ?left)
          (set-attr @self hunger (max 0.0 (- (attr @self hunger) k-bite-relief)))
          (charge-body)
          (if (> ?left 1)
              (then (set-attr ?food bites (- ?left 1)))
              (else
                (end-beliefs-about ?food [/exclude condition|internment|EAT])
                (begin-belief {?food condition [k consumed]})
                (destroy-entity ?food)
                (if ?owner
                    (then (record-crime @self ?owner steal steal @u @u)))))
          (set-outcome ?EAT /succ)))))

; How many bites eat any food: a served portion, a fruit, a pie.
(define-const k-food-bites 2)

; A bite relieves its share of the hunger a meal relieves (half a hunger in all, over a portion's
; bites).
(define-const k-bite-relief 0.25)

; How long a bite takes.
(define-const k-bite-seconds 3)
