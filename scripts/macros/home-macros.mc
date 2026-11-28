; ----------------------------------------------------------------------------
; home-macros - the household's standing meal hours, the hours the woman of the house sets, and
; its table: the hours its members keep at home over breakfast and supper.
; ----------------------------------------------------------------------------

(define-macro household-breakfast-hour () 6)
(define-macro household-lunch-hour ()     12)
(define-macro household-supper-hour ()    18)
(define-macro household-table-hours ()    1)
; A member's claim to cook for his household (cook-claim-of): the wife's over any other woman's
; over a daughter's over the head's over anyone else's.
(define-macro cook-wife-claim ()     4)
(define-macro cook-woman-claim ()    3)
(define-macro cook-daughter-claim () 2)
(define-macro cook-head-claim ()     1)
