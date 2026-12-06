; ----------------------------------------------------------------------------
; take-leave (driver) - a talk @self is in with others is talked out (talked-out): nobody in it has
; anything left to say, and he has heard something in it. He means to say his goodbye to it, and
; saying it to its end ends his part (thinks/talk-over-think.mc). A man whose hail obliges him in it
; (obligation-hail) - an officer of the law, his master, his mother or father - is his to dismiss:
; he keeps from his goodbye until that man has been quiet in it for k-obliger-wait-minutes.
; ----------------------------------------------------------------------------

(driver take-leave-driver
  (role ?talk {?talk participant @self}:?part
    (when (and (in-talk @self ?talk)
               (other-participant-in ?talk)
               (talked-out ?talk ?part))
          (poll (not (obliger-waiting ?talk))))
    (declare-utility want default)
    (effects (maintain-proposal {@self say-goodbye ?talk (formulaic leave-taking bye)} /caused_by ?part
                                          [/activity ?talk]))))

; (obliger-waiting ?talk) - another participant of ?talk whose hail obliges @self spoke in it, or joined
; it, less than k-obliger-wait-minutes ago.
(define-func obliger-waiting (?talk)
  (bind @false ?waiting)
  (for-each ?participant (talk-participants ?talk)
    (if (and (neq ?participant @self)
             (obligation-hail ?participant)
             (< (quiet-seconds ?participant ?talk) (* 60.0 k-obliger-wait-minutes)))
        (then (bind @true ?waiting) (break))))
  ?waiting)

; (quiet-seconds ?participant ?talk) - the seconds since ?participant last said a line in ?talk's log,
; or since he took his part in it when he has said none there.
(define-func quiet-seconds (?participant ?talk)
  (bind (any {?talk participant ?participant}) ?joined)
  (bind 0.0 ?quiet)
  (if (is-belief ?joined)
      (then (bind (elapsed /seconds /float ?joined) ?quiet)))
  (for-each ?line (bb-public-read-keys ?talk bbk-line)
    (if (eq ?line.subject ?participant)
        (then (bind (min ?quiet (elapsed /seconds /float ?line)) ?quiet))))
  ?quiet)
