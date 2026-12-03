; ----------------------------------------------------------------------------
; spent-terms - terms carried out are spent: when an intent held terms caused ends
; /succ, the terms end with it.
; ----------------------------------------------------------------------------

(reflex {@self intent ? /succ}:?intent
  (effects
    (for-each ?threat (every {@self terms ? ?})
      (if (has-cause ?intent ?threat)
          (then (end-belief ?threat))))))
