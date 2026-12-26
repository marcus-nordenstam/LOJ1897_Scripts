; ----------------------------------------------------------------------------
; pursue-acquire - an intent to come to hold an instance of ?kind. Fetching one he keeps at
; home comes first. An acquisition a killing caused is COVERT - no purchase record to trace
; back to it - so an acquaintance procures it; any other is bought openly. While crime is
; enabled, stealing from a shop is the last resort. A shop is searched for while he knows
; none. Any means concluding ends the intent.
; ----------------------------------------------------------------------------


(driver {@self intent {@self acquire ?kind}}:?intent
  (and
    (try
      (role ?mine (is-a ?mine ?kind) {@self own ?mine} (spatial ?mine building (any /most-substantial {@self home ?}).target)
                  -{@self get ?mine /fail /(caused-by ?intent)}
        (belief (unknown (spatial ?mine held-by)))
        (declare-utility always-pick)
        (effects (maintain-proposal {@self get ?mine}))))
    (try
      (role -?shop ^shop)
      (belief -{@self find-building shop ? /fail})
      (effects (maintain-proposal {@self find-building shop (current-exterior @self)})))
    (try
      (role ?shop ^shop (select (policy first-match))
        (belief (not (has-cause ?intent {@self intent {@self kill ?}})))
        (effects
          (maintain-proposal {@self buy ?kind}
            /(activity (held-role customer))
            /(feasible (>= (carrying-cash-pile-count @self) (price ?kind)))
            /(cost (money-cost-util (carrying-cash-pile-count @self) (price ?kind)))))))
    (try
      (role ?agent <living-human ?agent> <ever-acquainted @self ?agent>
        (belief (has-cause ?intent {@self intent {@self kill ?}}))
        (effects
          (maintain-proposal {@self hire-procure ?agent ?kind}
            /(feasible (>= (carrying-cash-pile-count @self) (+ (price ?kind) k-procure-fee)))
            /(cost (money-cost-util (carrying-cash-pile-count @self) (+ (price ?kind) k-procure-fee)))))))
    (try
      (role ?shop ^shop (select (policy first-match))
        (when (> (crime-scale) 0.0))
        (declare-utility fallback)
        (effects (maintain-proposal {@self steal @unknown ?kind}))))))

; k-procure-fee: the coins a hired procurer takes on top of the item's price. Tunable.
(define-const k-procure-fee 20)
