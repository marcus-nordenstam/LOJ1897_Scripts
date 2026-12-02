; ----------------------------------------------------------------------------
; social-consts.mc - the social constants.
;
; Whom a mind knows, and how well, is read off its bonds: {@self (labels-named-under [k <ties>]) ?x}
; holds for anyone @self holds a bond with at least that close (acquaintance-ties = knows them at
; all; the tie groups nest under relationship, concepts.mon), and {@self (labels-under [k <group>]..) ?x}
; for his relations by kinship group (concepts.mon kinship-group, declared on the bond labels in
; states.mon by (under <group>..)).
; ----------------------------------------------------------------------------



; How long a hail waits for its answer before it is given up (hail-task's opening).
(define-const k-hail-answer-minutes 2)


; The age from which a man talks, and is talked with (may-talk-with, funcs/acquaintance.mc).
(define-const k-talk-min-age 6)

; How near another man's home is to @self's for him to be @self's neighbour, in metres
; (thinks/classify/classify-neighbour.mc).
(define-const k-neighbour-metres 50.0)
