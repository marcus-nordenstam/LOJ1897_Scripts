; ----------------------------------------------------------------------------
; acquisition-consts.mc - the acquire / steal chain's coin amounts: the agent fee a hirer
; pays, and what a bribe and a blackmail demand cost.
; ----------------------------------------------------------------------------



; k-procure-fee: the coins a hired procurer takes on top of the item's price. Tunable.
(define-const k-procure-fee 20)

; k-bribe-coins: the coins a briber counts out of his carrying-cash-pile for his victim. Tunable.
(define-const k-bribe-coins 5)

; k-blackmail-coins: the coins a blackmailer demands and his victim counts out to pay him. Tunable.
(define-const k-blackmail-coins 20)
