; ----------------------------------------------------------------------------
; accept-lover - having heard someone say they are now @self's lover (take-lover), @self takes them
; as a lover in turn when attracted to them, or when the stray in their own character carries
; them along. A lover bond is built on attraction, so it grounds @self's own pull towards them.
; ----------------------------------------------------------------------------


; How readily @self takes ?suitor as a lover: the pull towards them (none when he holds no
; belief of one), or the stray in their own character, whichever is the greater.
(define-func lover-acceptance (?suitor)
  (any {@self infidelity-disposition ?infidelity-disposition=0.0})
  (prob {@self fancy|desire|crave ?suitor}): ?pull
  (max (flip (substantial ?pull) ?pull 0.0) ?infidelity-disposition))

(think accept-lover
  (rng-stream marriages)
  (lint-waive say-search)
  (belief {@self age-band [k young-adult|middle-aged|mature|elderly]}
    (role ?suitor {?suitor isa [k human], condition [k alive]}
                  {?suitor SAY (msg {@i lover @you}) @self /past}
                  -{@self lover ?suitor}
      (when (latch-eval (chance (lover-acceptance ?suitor))))
      (effects
        (begin-belief {@self lover ?suitor})
        (feel-stance ?suitor [k attraction] k-lover-attraction-felt)))))
