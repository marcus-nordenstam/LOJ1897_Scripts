; ----------------------------------------------------------------------------
; take-leave (driver) - a talk @self has his leave to take of (leave-due, funcs/talk.mc) is talked out
; (talked-out, drivers/stay-in-talk-driver.mc): nothing has been said in it for k-talk-lull-minutes, judged
; by whichever of its men thinks first once it has. Presented, he takes his leave of it for nothing in
; particular, a courtesy, the closing's first step; unpresented his part just ends (thinks/talk-over-think.mc).
; He takes his leave (tasks/say-goodbye-task.mc), a rebuff when one in it is one he is averse to
; (leave-line); his part ends once it is over or the closing's bound has passed (closing-done). A man whose hail obliges him, taken up in it
; (obligation-hail) - an officer of the law, his master, his mother or father - is his to dismiss:
; he keeps from his goodbye until that man has been quiet in it for k-obliger-wait-minutes.
; ----------------------------------------------------------------------------

(driver take-leave-driver
  (lod presented)
  (role ?talk {?talk participant @self}:?part
    (when (leave-due ?talk)
          (poll (talked-out ?talk ?part))
          (poll (not (obliger-waiting ?talk))))
    (declare-utility want default)
    (effects (maintain-proposal {@self say-goodbye ?talk @nothing} /(caused-by ?part)
                                          /(activity ?talk)))))

; (obliger-waiting ?talk) - another participant of ?talk whose hail of @self obliges him and he took up
; there (took-up-in) spoke in it, or joined it, less than k-obliger-wait-minutes ago.
(define-func obliger-waiting (?talk)
  (bind @false ?waiting)
  (for-each ?participant (talk-participants ?talk)
    (if (and (neq ?participant @self)
             (obligation-hail ?participant)
             (took-up-in ?talk ?participant)
             (< (quiet-seconds ?participant ?talk) (* 60.0 k-obliger-wait-minutes)))
        (then (bind @true ?waiting) (break))))
  ?waiting)

; (quiet-seconds ?participant ?talk) - the seconds since ?participant last said a line in ?talk's log,
; or since he took his part in it when he has said none there.
(define-func quiet-seconds (?participant ?talk)
  (bind (any /most-substantial {?talk participant ?participant}) ?joined)
  (bind 0.0 ?quiet)
  (if (is-belief ?joined)
      (then (bind (elapsed /seconds /float ?joined) ?quiet)))
  (for-each ?line (bb-public-read-keys ?talk bbk-line)
    (if (eq ?line.subject ?participant)
        (then (bind (min ?quiet (elapsed /seconds /float ?line)) ?quiet))))
  ?quiet)
