; ----------------------------------------------------------------------------
; speech-value (reflexes) - what a belief is worth saying, read once when it is minted: one of
; @self's own worth telling as news (has-flag .. news-worthy) is news, one about third parties alone
; worth passing on (has-flag .. gossip-worthy) is gossip ({?wife husband @self} is his own bond seen
; from its other end, no gossip). The drivers that tell them read these states, and each ends with
; the belief it is worth telling: what no longer holds is no news.
; ----------------------------------------------------------------------------

(reflex {@self (flag-labels news-worthy) ? /ever}:?told
  (when (and (dirty-born) (has-flag ?told news-worthy)))
  (effects (begin-belief {@self news ?told})))

(reflex {?other (flag-labels gossip-worthy) ? /ever}:?heard
  (when (and (dirty-born) (not (involved-in @self ?heard)) (has-flag ?heard gossip-worthy)))
  (effects (begin-belief {@self gossip ?heard})))

(reflex {@self (flag-labels news-worthy) ? /ever}:?told
  (when (and (dirty-ended) (substantial (any {@self news ?told}))))
  (effects (end-belief {@self news ?told})))

(reflex {?other (flag-labels gossip-worthy) ? /ever}:?heard
  (when (and (dirty-ended) (neq ?other @self) (substantial (any {@self gossip ?heard}))))
  (effects (end-belief {@self gossip ?heard})))
