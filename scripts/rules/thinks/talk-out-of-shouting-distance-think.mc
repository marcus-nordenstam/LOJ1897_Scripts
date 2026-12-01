; ----------------------------------------------------------------------------
; talk-out-of-shouting-distance (think). Walked out of shouting distance of everyone else he knows to be in his
; talk, @self has left it, and goes without a word. While a hail stands in it he has not: its hailer is
; coming into it, as talk-alone waits for him (thinks/talk-alone-think.mc).
; ----------------------------------------------------------------------------

(think talk-out-of-shouting-distance
  (role ?talk {?talk participant @self} {?talk venue ?}
    (when (and (other-participant-in ?talk) (out-of-shouting-distance ?talk)
               (unsubstantial (bb-public-any ?talk bbk-hail))))
    (effects (clear-participant ?talk))))

; (out-of-shouting-distance ?talk) - nobody else on ?talk's board would hear @self shout: he has walked
; away from it.
(define-func out-of-shouting-distance (?talk)
  (bind @true ?away)
  (for-each ?participant (talk-participants ?talk)
    (if (and (neq ?participant @self) (in-shouting-distance ?participant))
        (then (bind @false ?away) (break))))
  ?away)
