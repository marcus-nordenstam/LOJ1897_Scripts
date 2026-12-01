; ----------------------------------------------------------------------------
; social-consts.mc - the social constants.
;
; Whom a mind knows, and how well, is read off its bonds: {@self (closeness-labels <tier>) ?x}
; holds for anyone @self holds a bond with at least that close (acquaintance = knows them at
; all), and {@self (group-labels [k <group>]..) ?x} for his relations by kinship group (concepts.mon
; kinship-group). Both folds are declared on the bond labels in states.mon ((closeness <tier>),
; (in-group <group>..)).
; ----------------------------------------------------------------------------



; How long a hail waits for its answer before it is given up (hail-task's opening).
(define-const k-hail-answer-minutes 2)

