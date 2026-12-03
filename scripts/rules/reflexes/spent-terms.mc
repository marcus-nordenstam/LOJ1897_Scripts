; ----------------------------------------------------------------------------
; spent-terms - terms carried out are spent: when an intent held terms caused ends /succ, the
; terms end with it, standing terms excepted.
; ----------------------------------------------------------------------------

(reflex {@self intent ? /succ}:?intent
  (effects
    (for-each ?terms (every {@self terms ? ?})
      (if (and (has-cause ?intent ?terms) (not (standing-terms ?terms)))
          (then (end-belief ?terms))))))
