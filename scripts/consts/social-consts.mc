; ----------------------------------------------------------------------------
; social-consts.mc - the social constants.
;
; Whom a mind knows, and how well, is read off its bonds: {@self (closeness-labels <tier>) ?x}
; holds for anyone @self holds a bond with at least that close (acquaintance = knows them at
; all), and {@self (kin-labels) ?x} for blood relations. Both folds are declared on the bond
; labels in states.mon ((closeness <tier>), (kin)).
; ----------------------------------------------------------------------------



; How long a hail waits for its answer before it is given up (hail-task's opening).
(define-const k-hail-answer-minutes 2)

