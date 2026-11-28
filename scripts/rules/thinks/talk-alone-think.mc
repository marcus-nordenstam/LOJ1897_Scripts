; ----------------------------------------------------------------------------
; talk-alone (think). Left alone in a talk, @self leaves it, which releases it. A
; talk with nobody else in it is over, so leaving it waits on no act of his winning his body. A man
; who has just taken up a hail made in it is alone in it only until the hailer takes his part: while
; a hail stands in it, it is not over.
; ----------------------------------------------------------------------------

(think talk-alone
  (role ?talk {?talk participant @self} {?talk venue ?}
    (when (and (not (other-participant-in ?talk))
               (unsubstantial (bb-public-any ?talk bbk-hail))))
    (effects (clear-participant ?talk))))
