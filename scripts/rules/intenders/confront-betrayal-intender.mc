; ----------------------------------------------------------------------------
; confront-betrayal - a man or woman whose partner keeps a lover says so to the partner's face, once,
; out of the anger it left (reflexes/reactions-reflex.mc). One who means to kill either of the two
; keeps silent, since it would advertise the motive, and so does one who goes in fear of the partner.
; ----------------------------------------------------------------------------

(intender confront-betrayal
  (cooldown 1 d try-until-succ)
  (lint-waive say-search)
  (role ?partner <living-human ?partner>
                 {@self (faithful-tie-labels) ?partner}
                 {@self emotion anger ?partner}:?anger
                 (select (policy first-match))
    (role ?interloper {?partner lover ?interloper}
                      -{?partner spouse ?interloper}
                      -{@self SAY (msg {?partner lover ?interloper}) ?partner /succ /ever}
                      (select (policy first-match))
      (belief -{@self intent {@self kill ?partner}}
              -{@self intent {@self kill ?interloper}}
              -{@self emotion fear ?partner})
      (declare-utility want)
      (effects
        (maintain-intent {@self intent {@self SAY (msg /utterable {?partner lover ?interloper}) ?partner}} /(caused-by ?anger))))))
