; A man who has cut out an heir and has no kin left to leave his estate to leaves it beyond his kin -
; to a friend, else to his parish, else to a church he knows - and never to the one he cut out
; (will-duty, thinks/inheritance-think.mc, keeps to kin).
(think will-beyond-kin
  (belief {@self disinherit ? /ever}
    (when (poll (empty (kin-heirs))))
    (preemptive-or
      (try
        (role ?heir {@self friend ?heir} {?heir condition [k alive]}
                    -{@self disinherit ?heir /ever}
          (select (score (+ 1.0 (dearness ?heir))))
          (effects (maintain-belief {@self duty-to ?heir write-will}))))
      (try
        (role ?heir [k church-org] {@self member-of ?heir}
          (effects (maintain-belief {@self duty-to ?heir write-will}))))
      (try
        (role ?heir [k church-org]
          (select (policy first-match))
          (effects (maintain-belief {@self duty-to ?heir write-will})))))))

; (kin-heirs) - the kin @self would leave his estate to: his spouse, children and siblings living, none
; he has cut out.
(define-func kin-heirs ()
  (bind [] ?heirs)
  (for-each ?kin (every {@self spouse|child|sibling ?})
    (bind ?kin.target ?heir)
    (if (and (substantial (any {?heir condition [k alive]}))
             (none {@self disinherit ?heir /ever}))
        (then (bind (concat ?heirs ?heir) ?heirs))))
  ?heirs)
