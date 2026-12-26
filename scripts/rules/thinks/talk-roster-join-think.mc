; ----------------------------------------------------------------------------
; talk-roster-join (think). Who is in my talk is what its board says (talk-participants): a
; participant there who is not yet a participant of it in my mind takes part in it from now - in my own
; mind, as every participant does for himself (funcs/talk.mc). A participant joining the set pushes
; every participant reading it.
; ----------------------------------------------------------------------------

(think talk-roster-join
  (role ?talk {?talk participant @self} {?talk venue ?}
    (belief (roster-lacks ?talk))
    (effects (roster-add ?talk))))

; (roster-lacks ?talk) - a participant in ?talk is not yet a participant of it in @self's mind.
(define-func roster-lacks (?talk)
  (bind @false ?lacks)
  (for-each ?participant (talk-participants ?talk)
    (if (unsubstantial (any {?talk participant ?participant}))
        (then (bind @true ?lacks) (break))))
  ?lacks)

; (roster-add ?talk) - every participant in ?talk takes part in it from now in @self's mind.
(define-func roster-add (?talk)
  (for-each ?participant (talk-participants ?talk)
    (if (unsubstantial (any {?talk participant ?participant}))
        (then (begin-belief {?talk participant ?participant})))))
