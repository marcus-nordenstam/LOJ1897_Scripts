; ----------------------------------------------------------------------------
; act-utility (define-func /act-utility) - what an act is to @self: its reward less its cost, in
; utility value units, one signed number.
;
; The engine asks it at every selection, in @self's own mind, of each act that competes - an act no
; task of his stands above - with ?act the proposed act. It moves the act's value within its band and
; never across it; one it takes to the floor or below is dropped, unless it is an obligation or
; above, or it runs uninterruptable. A sub-act rides its activity's utility and is never asked.
; ----------------------------------------------------------------------------

(define-func /act-utility act-utility (?act)
  0)
