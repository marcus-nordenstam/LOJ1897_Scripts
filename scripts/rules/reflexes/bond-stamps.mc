; ----------------------------------------------------------------------------
; bond-stamps (reflex) - the bonds born with a feeling already in them: a mother's for the child
; she bore, a newborn's for his mother, and the care a vow pledges. A stamp is one very strong
; experience, felt on the bond's birth and caused by the act that made the bond; the newborn
; never perceives his birth, so his stamp names no act.
; ----------------------------------------------------------------------------

(reflex {@self child ?baby /caused_by ?give-birth}:?child
  (when (dirty-born))
  (effects
    (feel-stance ?baby [k care] k-care-stamp-felt ?give-birth)
    (feel-stance ?baby [k warmth] k-warmth-stamp-felt ?give-birth)))

(reflex {@self mother ?woman}:?mother
  (when (dirty-born))
  (effects
    (feel-stance ?woman [k care] k-care-stamp-felt)
    (feel-stance ?woman [k warmth] k-warmth-stamp-felt)))

(reflex {@self spouse ?partner /caused_by ?vow}:?spouse
  (when (dirty-born))
  (effects (feel-stance ?partner [k care] k-care-stamp-felt ?vow)))

; A bond's stamp: care lands at 0.9 even under its bond's stiffness (0.2), warmth at 0.6.
(define-const k-care-stamp-felt 22.5)

(define-const k-warmth-stamp-felt 3.0)
