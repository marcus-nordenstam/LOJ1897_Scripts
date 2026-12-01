; ----------------------------------------------------------------------------
; wonder-identity (reflexes) - what @self wonders of who a man is (R14, R31; funcs/identity.mc): a
; man he comes to know only from lines, or whose name he comes to hold, wonders him what would tell
; who he is; a name doubted against another's face (R12) wonders him the true one; and a wonder ends
; once what it asked is held, or the man it asked after is reconciled into one seen.
; ----------------------------------------------------------------------------

(reflex {?man isa [k human]}
  (when (and (dirty-born) (reported ?man)))
  (effects (wonder-identity ?man)))

(reflex {?man name ?name}
  (when (or (dirty-born) (dirty-edited)))
  (effects
    (end-settled-wonders)
    (wonder-identity ?man)))

(reflex {?man name ?name /maybe}
  (when (dirty-edited))
  (effects (wonder-true-name ?man)))

(reflex {@self wonder ?asked}:?wonder
  (when (and (dirty-edited) (is-object (whom-asked ?asked)) (identity-settled ?wonder)))
  (effects (end-belief ?wonder)))

; (wonder-true-name ?man) - @self, knowing ?man by his face, holds his name only at maybe: another
; man's face contests it (R12), and he wonders which name is his.
(define-func wonder-true-name (?man)
  (if (and (not (reported ?man)) (not (wondered-ever ?man)))
      (then (begin-belief {@self wonder {?man name ?}}))))

; (identity-settled ?wonder) - what ?wonder asked of who a man is needs no answer now: the man himself
; asked after is known by more than lines - reconciled into one seen - or the name asked for is held.
(define-func identity-settled (?wonder)
  (bind ?wonder.target ?asked)
  (if (is-object ?asked)
      (then (not (reported ?asked)))
      (else (substantial (any ?asked)))))

; (end-settled-wonders) - every wonder @self holds of who a man is that needs no answer now ends. The
; name that answers one may land on the reconciliation-absorbed side, and the wonder then asks of the
; survivor.
(define-func end-settled-wonders ()
  (for-each ?wonder (every {@self wonder ?})
    (if (and (is-object (whom-asked ?wonder.target)) (identity-settled ?wonder))
        (then (end-belief ?wonder)))))
