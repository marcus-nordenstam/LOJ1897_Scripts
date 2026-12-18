; ----------------------------------------------------------------------------
; obligation-attend - an invitation obliges @self to attend the occasion, owed to the host who
; invited him; hosting an occasion obliges its host to attend it. Attending discharges it.
; ----------------------------------------------------------------------------

(reflex {?host invite-guest @self ?occ /succ}:?invite-guest
  (when (none {@self obligation {@self attend ?occ} ?}))
  (effects (begin-belief {@self obligation {@self attend ?occ} ?host /(caused_by ?invite-guest)})))

(reflex {?occ host @self}:?hosting
  (when (none {@self obligation {@self attend ?occ} ?}))
  (effects (begin-belief {@self obligation {@self attend ?occ} @nothing /(caused_by ?hosting)})))

(reflex {@self attend ?occ /succ}
  (when {@self obligation {@self attend ?occ} ?})
  (effects (end-belief {@self obligation {@self attend ?occ} ?})))
