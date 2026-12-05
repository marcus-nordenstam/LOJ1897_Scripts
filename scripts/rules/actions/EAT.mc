; ----------------------------------------------------------------------------
; EAT ?food ?owner - eat a whole food item, a dish, a meal, a fruit, bite by bite: each bite takes
; k-bite-minutes and its share of a meal's hunger relief, and the bite that finishes it is the act's
; /succ. Never a pile: food kept in one is served out of it first (SERVE). Each timestep of the act
; eats the bites whose minutes it ends, and its last eats every bite left: presented, a bite goes down
; every k-bite-minutes and an EAT cut short leaves the bites not yet eaten; unpresented, the one
; timestep is the whole act. His body is charged as he eats (charge-body), so he feels the meal as he
; eats it, not at the next hour.
;
; It runs on the mouth as well as the body: a man does not talk with his mouth full, so a line waits
; for the bite.
; ?food is @consumed: once eaten the memory holds its kind, {@self EAT [k pie]}, what he ate.
; ?owner is the wronged party when the food is STOLEN, 0 when it is his own; a non-zero ?owner
; lands on the crime ledger.
; ----------------------------------------------------------------------------


(action {@self EAT ?food ?owner}:?EAT
  (construed-act sensual-act)
  (tar [k food] @object @consumed)
  (motor body-motor mouth-motor)
  (belief-timeout 30 min)
  (duration (seconds (* k-bite-minutes (attr ?food bites)) min))
  (effects
    (check (spatial @self can-reach ?food /env))
    (bind (seconds k-bite-minutes min) ?bite-seconds)
    (bind (- (floor (/ /float (act-elapsed) ?bite-seconds)) (floor (/ /float (- (act-elapsed) (act-dt)) ?bite-seconds)))
          ?bites-ended)
    (bind (max /float ?bites-ended (flip (>= (act-elapsed) (act-length)) (attr ?food bites) 0)) ?bites)
    (if (> ?bites 0.0)
        (then
          (set-attr @self hunger (max 0.0 (- (attr @self hunger) (* /float k-bite-relief ?bites))))
          (charge-body)
          (set-attr ?food bites (- /float (attr ?food bites) ?bites))))
    (if (= (attr ?food bites) 0)
        (then
          (end-beliefs-about ?food [/exclude condition|internment|EAT])
          (begin-belief {?food condition [k consumed]})
          (destroy-entity ?food)
          (if ?owner
              (then (record-crime @self ?owner steal steal @u @u)))
          (set-outcome ?EAT /succ)))))

; A served portion is one meal of bites: each bite takes a bite's minutes and relieves its share
; of the hunger a meal relieves (half a hunger in all).
(define-const k-bite-relief 0.16666667)

(define-const k-bite-minutes 10)
