; ----------------------------------------------------------------------------
; stack_bury - the dumb hands act of stack iteration. Files the held ?doc at ?stack's
; BOTTOM (the grip releases as part of the bury), beneath every other filing.
; ----------------------------------------------------------------------------


(action {@self STACK-BURY ?doc ?stack}:?STACK-BURY
  (within-reach)
  (motor body-motor)
  (duration (seconds 1 min))
  (effects
    ; The twin of STACK-TAKE's: a man files a paper in the pile he is standing at.
    (check (spatial @self can-reach ?stack /env))
    (bury ?doc ?stack)
    ; The paper is on a pile again, so it owes none a return: the note STACK-TAKE wrote when
    ; it came off one is discharged here, by the act that put it back.
    (bb-clear ?doc from-stack)
    ; He is still standing at the pile he just filed into - the twin of STACK-TAKE's re-look.
    (tolerate (observe (spatial ?stack top /env)))
    (set-outcome ?STACK-BURY /succ)))
