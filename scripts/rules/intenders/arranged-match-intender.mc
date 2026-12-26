; ----------------------------------------------------------------------------
; arranged-match - a father whose life aims at respectability or wealth resolves to marry an
; unmarried daughter to a man of his own class. pursue-arrange-match carries it out
; (tasks/arrange-match-task.mc): the daughter is told to wed him or be disinherited, and both
; are told they are betrothed.
; ----------------------------------------------------------------------------

(intender arranged-match
  (answer half-hourly)
  (cooldown 1 m try-once)
  (rng-stream marriages)
  (belief ?aim {@self life-aim respectability-aim|wealth-aim}:?aim
              {@self class-situation ?class}
    (role ?daughter <living-human ?daughter>
                    {@self child ?daughter}
                    <a-woman ?daughter>
                    {?daughter age-band young-adult}
                    -{?daughter spouse|fiancee ?}
                    (select (policy first-match))
      (role ?groom <living-human ?groom>
                   <a-man ?groom>
                   {?groom name ?}
                   {?groom age-band young-adult|middle-aged}
                   {?groom class-situation ?class}
                   -{?groom spouse|fiancee ?}
                   (none {@self (flag-labels cannot-marry) ?groom})
                   (select (policy first-match))
        (when (latch-eval (chance 0.02)))
        (declare-utility want)
        (effects (maintain-intent {@self intent {@self arrange-match ?daughter ?groom}} /(caused-by ?aim)))))))
