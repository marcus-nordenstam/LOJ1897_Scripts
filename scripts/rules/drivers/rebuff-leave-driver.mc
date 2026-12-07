; ----------------------------------------------------------------------------
; rebuff-leave (driver) - @self is in a talk with one he is averse to (averse-to, funcs/friendship.mc) and
; has nothing left to say in it (agenda-for, funcs/talk.mc): he turns his back on it, taking his leave of
; it for nothing in particular, and his goodbye is a rebuff (leave-line, funcs/talk.mc); saying it to its
; end ends his part (thinks/talk-over-think.mc).
; ----------------------------------------------------------------------------

(driver rebuff-leave-driver
  (role ?talk {?talk participant @self}:?part
    (when (and (leave-due ?talk) (averse-in ?talk) (not (agenda-for ?talk))
               (unsubstantial (bb-public-any ?talk bbk-hail))))
    (declare-utility want default)
    (effects (maintain-proposal {@self say-goodbye ?talk @nothing} /caused_by ?part
                                          [/activity ?talk]))))

; (averse-in ?talk) - another participant of ?talk is one @self is averse to.
(define-func averse-in (?talk)
  (bind @false ?averse)
  (for-each ?participant (talk-participants ?talk)
    (if (and (neq ?participant @self) (averse-to ?participant))
        (then (bind @true ?averse) (break))))
  ?averse)
