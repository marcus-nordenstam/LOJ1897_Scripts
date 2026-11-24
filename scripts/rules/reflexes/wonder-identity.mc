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
