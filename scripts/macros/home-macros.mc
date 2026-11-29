; ----------------------------------------------------------------------------
; home-macros - the household's cook claims. Its meals are tables/household-meals.mc.
; ----------------------------------------------------------------------------

; A member's claim to cook for his household (cook-claim-of): the wife's over any other woman's
; over a daughter's over the head's over anyone else's.
(define-macro cook-wife-claim ()     4)
(define-macro cook-woman-claim ()    3)
(define-macro cook-daughter-claim () 2)
(define-macro cook-head-claim ()     1)
