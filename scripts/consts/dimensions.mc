; ----------------------------------------------------------------------------
; dimensions.mc - the value dimensions' constants.
; ----------------------------------------------------------------------------

; --- per-observer repute fold (uniform for @self and a tracked other) ------------
; repute reads BANDED conduct beliefs {X <dim> <conduct-level>} + {X piety},
; the {X decorum} float, and per-observer chastity - all keyed on ?who, so ONE fold
; serves self-repute (?who = @self) and other-repute (?who = a tracked person). An
; absent band reads `fair` (unknown -> benefit of the doubt, 0.65), so an unknown
; other reads RESPECTABLE and only accumulated negative evidence drags them down;
; reputation sharpens only with evidence.

; An unknown band reads fair: the benefit of the doubt.
(define-const k-unknown-band-virtue 0.65)
