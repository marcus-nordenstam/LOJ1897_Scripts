; ----------------------------------------------------------------------------
; remove-ad ?org ?job - take the notice for ONE post down, once that post is filled.
; The exact twin of post-ad: that task minted {?org display-ad ?job}, this one ends it,
; and between them the belief says exactly what the board shows.
;
; The notice is found the way it was posted - at a church, among the job-descriptions
; @self penned ({@self WRITE ?ad ? /succ} is the record of his own hand, and it is what
; tells his notice from another firm's). DESTROY-ENTITY takes it off the board, and the
; paper being gone is what ends the standing state: the belief is never retired ahead of
; the thing it describes. One sequence: go to a board, destroy the notice found there,
; end the standing belief.
; ----------------------------------------------------------------------------

(task {@self remove-ad ?org ?job}:?remove-ad
  (belief-timeout 15 min)
  (aspect labour)
  (tar [k org] @object)
  (aux [k job] @object)
  (sequence
    (role ?board [k church-building] (select (score (near @self ?board)) (policy roulette unknown-last))

      (stage
        (effects
          (if (not (stands [k reach] ?board))
              (then (maintain-proposal {@self go-to ?board [k reach]})))))

      (stage
        (effects
          (for-each ?WRITE (every {@self WRITE ? ? /succ})
            (bind ?WRITE.target ?ad)
            (if (and (is-a ?ad [k job-posting])
                     (spatial @self can-reach ?ad /env))
                (then (maintain-proposal {@self DESTROY-ENTITY ?ad})
                      (break))))))

      ; The notice is down; strike the date off the seat's line, and the act's conclusion
      ; ends the belief that it stood.
      (stage
        (role ?reg {?org employee-register ?reg})
        (effects
          (if (not (stands [k reach] ?reg))
              (then (maintain-proposal {@self go-to ?reg [k reach]})))))
      (stage
        (belief {?org employee-register ?reg}
                    (spatial @self can-reach ?reg /env))
        (when {?job job-id ?job-id})
        (effects
          (maintain-proposal {@self STRIKE-ADVERT ?reg ?job-id})))
      ; Ended WITH the conclusion, not in the act's postlude - the proposing rung reads this
      ; belief, and a maintained proposal is reaped the instant its gate falls.
      (stage
        (effects
          (end-belief {?org display-ad ?job})
          (set-outcome ?remove-ad /succ))))))
