; ----------------------------------------------------------------------------
; spent-terms - terms carried out are spent: when the intent to do their outcome, which they caused,
; ends /succ, the terms end with it, standing terms excepted. An intent to do anything else they caused
; on the way - a line said to the man - spends nothing.
; ----------------------------------------------------------------------------

(reflex {@self intent ? /succ}:?intent
  (effects
    (for-each ?terms (every {@self terms ? ?})
      (if (and (has-cause ?intent ?terms) (terms-outcome-intent ?intent ?terms) (not (standing-terms ?terms)))
          (then (end-belief ?terms))))))
