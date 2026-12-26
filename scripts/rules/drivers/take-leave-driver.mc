; ----------------------------------------------------------------------------
; take-leave (driver) - a talk @self has his leave to take of (leave-due, funcs/talk.mc) is talked out
; (talked-out): nothing has been said in it for k-talk-lull-minutes, judged
; by whichever of its men thinks first once it has. Presented, he takes his leave of it for nothing in
; particular, a courtesy, the closing's first step; unpresented his part just ends (thinks/talk-over-think.mc).
; He takes his leave (tasks/say-goodbye-task.mc), a rebuff when one in it is one he is averse to
; (leave-line); his part ends once it is over or the closing's bound has passed. A man whose hail obliges him, taken up in it
; (obligation-hail) - an officer of the law, his master, his mother or father - is his to dismiss:
; he keeps from his goodbye until that man has been quiet in it for k-obliger-wait-minutes.
; ----------------------------------------------------------------------------

(driver take-leave-driver
  (lod presented)
  (role ?talk {?talk participant @self}:?part
    (belief (leave-due ?talk))
    (bind (quiet-from ?talk ?part) ?quiet-from)
    (bind (obliger-heard ?talk) ?obliger-heard)
    (when (talked-out ?quiet-from ?obliger-heard))
    (declare-utility want default)
    (effects (maintain-proposal {@self say-goodbye ?talk @nothing} /(caused-by ?part)
                                          /(activity ?talk)))))

; (talked-out ?quiet-from ?obliger-heard) - the talk quiet from ?quiet-from (quiet-from,
; drivers/stay-in-talk-driver.mc) has fallen quiet, and the last a man who obliges @self was heard in it,
; ?obliger-heard (obliger-heard), is k-obliger-wait-minutes gone.
(define-func talked-out (?quiet-from ?obliger-heard)
  (and (fallen-quiet ?quiet-from)
       (or (unsubstantial ?obliger-heard)
           (>= (elapsed /seconds /float ?obliger-heard) (* 60.0 k-obliger-wait-minutes)))))

; (obliger-heard ?talk) - the last line in ?talk of another participant whose hail of @self obliges him
; and he took up there (took-up-in), or that man's part in it when it came after; @nothing for none.
(define-func obliger-heard (?talk)
  (bind @nothing ?heard)
  (for-each ?participant (talk-participants ?talk)
    (if (and (neq ?participant @self)
             (obligation-hail ?participant)
             (took-up-in ?talk ?participant))
        (then
          (bind (last-heard-in ?talk ?participant) ?last)
          (if (and (is-belief ?last) (or (unsubstantial ?heard) (happened-since ?last ?heard)))
              (then (bind ?last ?heard))))))
  ?heard)

; (last-heard-in ?talk ?participant) - the last line ?participant said in ?talk's log, or his part in it
; when he has said none since he took it.
(define-func last-heard-in (?talk ?participant)
  (bind (any /most-substantial {?talk participant ?participant}) ?last)
  (for-each ?line (bb-public-read-keys ?talk bbk-line)
    (if (and (eq ?line.subject ?participant) (happened-since ?line ?last))
        (then (bind ?line ?last))))
  ?last)
