; ----------------------------------------------------------------------------
; bond-stamps (reflex) - the bonds born with a feeling already in them. A parent, a child or a
; sibling born into the bond - the bond begun at the birth, while one of the two is an infant -
; holds the strongest care for the other and likes him; a psychopath's own stamp is bent toward
; cherish. The vow pledges a spouse's care: a man's own spouse bond is born only at his wedding. A
; stamp is one very strong experience felt on the bond's birth. A kin bond learned later, a
; step-relation and an adoption get none: their care grows from life.
; ----------------------------------------------------------------------------

(reflex {@self parent|child|sibling ?kin}:?bond
  (when (dirty-born))
  (when (or (infant @self) (infant ?kin)))
  (effects (stamp-kin ?kin ?bond)))

(reflex {@self spouse ?partner}:?spouse
  (lint-waive reflex-duplicate-pattern)
  (when (dirty-born))
  (effects (feel-stance ?partner [k care] k-vow-care-stamp-felt ?spouse)))

; A kin stamp's care lands at the top of care (1.0) under its bond's stiffness (0.2); a vow's at 0.9;
; a stamp's warmth at 0.6, like.
(define-const k-kin-care-stamp-felt 25.0)

(define-const k-vow-care-stamp-felt 22.5)

(define-const k-warmth-stamp-felt 3.0)

; The psychopathy past which a kin stamp's care is bent, and how far a full psychopath's is bent: to
; 0.45 of the strongest, cherish.
(define-const k-psychopathy-stamp-onset 0.5)

(define-const k-psychopathy-care-bend 0.55)

; (infant ?person) - @self sees ?person, or knows himself, an infant.
(define-func infant (?person)
  (substantial (any {?person age-band [k infant]})))

; (stamp-kin ?kin ?bond) - the birth's stamp on @self's kin bond ?bond toward ?kin: the strongest care,
; bent by his psychopathy, and liking. Kin seated with no birth lived are stamped as if born with it
; (seed-kin-history, funcs/life-seeds.mc).
(define-func stamp-kin (?kin ?bond)
  (feel-stance ?kin [k care] (kin-care-stamp-felt) ?bond)
  (feel-stance ?kin [k warmth] k-warmth-stamp-felt ?bond))

; (kin-care-stamp-felt) - how strongly @self's care is stamped on a kin bond born with a birth: at its
; strongest, bent by his psychopathy past the onset.
(define-func kin-care-stamp-felt ()
  (any {@self psychopathy ?psychopathy=0.5})
  (bind (clamp (/ (- ?psychopathy k-psychopathy-stamp-onset) (- 1.0 k-psychopathy-stamp-onset)) 0.0 1.0)
        ?callous)
  (* k-kin-care-stamp-felt (- 1.0 (* k-psychopathy-care-bend ?callous))))
