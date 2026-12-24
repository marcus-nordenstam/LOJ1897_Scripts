
; (money-cost-util ?balance ?price): the FELT utility of a coin cost, scaled by the
; actor's marginal value of money - dear to a pauper (a thin carrying-cash-pile diverges toward the
; reserve floor), nothing to a lord. 0 for a free means.
(define-func money-cost-util (?balance ?price)
  (flip (<= ?price 0)
        0.0
        (* (* /float (/ k-money-reference-balance (max /float k-money-reserve-balance ?balance)) ?price)
           k-money-utility-scale)))

; (seed-carrying-cash-pile ?h): a new human's carrying-cash-pile - an empty coin pile stowed about him,
; which he feels - and his yearly pay day. Called by every creation path: the founder pass,
; the immigrant arrival, and a birth.
(define-func seed-carrying-cash-pile (?h)
  (create-entity pile (spatial ?h space /env)): ?carrying-cash-pile
  (set-attr ?carrying-cash-pile content-kind coin)
  (set-attr ?carrying-cash-pile count 0)
  (spatial-write ?carrying-cash-pile gripped-by ?h /env)
  (set-hidden ?carrying-cash-pile @true)
  (set-attr ?h carrying-cash-pile ?carrying-cash-pile)
  (register-annual-func k-wage-payday-month k-wage-payday-day pay-wage ?h))

; (pay-wage ?h): the year's wage into ?h's carrying-cash-pile - the income of the level his line
; on any wage book carries. Run by the calendar on his pay day; the books are the authority.
(define-func pay-wage (?h)
  (if (alive ?h)
      (then
        (for-each ?reg (env-entities employee-register)
          (if (and (table-match (attr ?reg writing) worker (name ?h) level ?level)
                   (table-match income-by-level level ?level income ?income))
              (then (pile-add (attr ?h carrying-cash-pile) ?income)))))))

; (carrying-cash-pile-count ?who): the coins ?who carries, 0 when he carries none.
(define-func carrying-cash-pile-count (?who)
  (any /most-substantial {?who carrying-cash-pile.count ?coins=0})
  ?coins)

; (described-count ?amount): the count the description ?amount (<a-coin-pile ..>) gives, 0 when none.
(define-func described-count (?amount)
  (bind 0 ?count)
  (if (is-list ?amount)
      (then
        (for-each ?item ?amount
          (if (and (is-content-relation ?item) (eq ?item.label count))
              (then (bind ?item.target ?count))))))
  ?count)

; (price-to ?coins ?who): ?coins, the price asked of a man of the lower class, asked of ?who by the class
; @self holds him to be of.
(define-func price-to (?coins ?who)
  (any /most-substantial {?who class-situation ?class=@nothing})
  (switch (kind ?class)
    (on upper (* ?coins 4))
    (on middle (* ?coins 2))
    (else ?coins)))

; The money curve tunables (were the C++ money_cost_util constants). money_utility_scale
; MUST match the engine k_utility_value_scale (utility_bands.h) - the felt cost lands on
; the same 0-1000 value scale every other (affect)/(cost) adjustment does.
(define-const k-money-reference-balance 100.0)   ; a comfortable liquid balance

(define-const k-money-reserve-balance 15.0)    ; survival floor the cost diverges toward

(define-const k-money-utility-scale 10.0)    ; = k_utility_value_scale

; The yearly pay day: the calendar pays every worker his year's wage (funcs/money.mc pay-wage).
(define-const k-wage-payday-month 12)

(define-const k-wage-payday-day 1)
