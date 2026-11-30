; ----------------------------------------------------------------------------
; money-consts.mc - the money tunables. Money is coin piles (content-kind coin, count the
; coins), moved by the general pile acts; a man's spendable money is his carrying-cash-pile,
; the coin pile he has stowed about him, whose count he feels.
; ----------------------------------------------------------------------------

; The money curve tunables (were the C++ money_cost_util constants). money_utility_scale
; MUST match the engine k_utility_value_scale (utility_bands.h) - the felt cost lands on
; the same 0-1000 value scale every other (affect)/(cost) adjustment does.
(define-const k-money-reference-balance 100.0)   ; a comfortable liquid balance
(define-const k-money-reserve-balance 15.0)    ; survival floor the cost diverges toward
(define-const k-money-utility-scale 10.0)    ; = k_utility_value_scale

; The yearly pay day: the calendar pays every worker his year's wage (funcs/money.mc pay-wage).
(define-const k-wage-payday-month 12)
(define-const k-wage-payday-day 1)

; The 0..1 wealth dimension: the estate a home stands for, normalised
; off the 0..100 surface (classify-wealth).
(define-const k-wealth-age-min 15)       ; the age a man's wealth is first reckoned
