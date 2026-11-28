; ----------------------------------------------------------------------------
; maintain-social-presence ?talk - @self's BODY in the talk ?talk: he stays where he stands
; and faces whom he is talking to. It hosts every line said in the talk, so its stance never
; competes with them, and every act within ?talk - talking with a man in it, or taking one into it
; (scope) - while an act within another talk competes with it. Whether he is in the talk is his part
; in it, {?talk participant @self}, and nothing reads this task for that
; (drivers/stay-in-talk-driver.mc).
; It is how he leaves: outbid, he says what draws him away (outbids), and withdrawn - the talk
; spent, or he wants it no more - he says goodbye; alone he simply goes. Whatever outbid it waits
; for the line. Until his leave-taking is on his mouth he has only made to go: wanted here again -
; supported, nothing outbidding his part and still in the talk - he stays.
; ----------------------------------------------------------------------------

; (stays-wanted ?presence ?talk) - @self's part in ?talk is wanted again: his ?presence is supported,
; nothing outbids it and he is still in the talk.
(define-func stays-wanted (?presence ?talk)
  (and (supported ?presence) (unsubstantial (outbids ?presence)) (in-talk @self ?talk)))

; (taking-leave ?talk) - a line of @self's to ?talk is on his mouth.
(define-func taking-leave (?talk)
  (substantial (any {@self SAY ? ?talk})))

(task {@self maintain-social-presence ?talk}:?maintain-social-presence
  (belief-timeout 2 h)
  (construed-act social-act)
  (category social (scope ?talk))
  (hosts social reply enter-talk)
  (tar @excl [k talk] @object)
  (lint-waive try-rungs-not-exclusive)
  (success-cond (not (in-talk @self ?talk)))
  (closing-transition
    (give-up 2 min)
    (sequence
      (stage
        (effects
          (if (stays-wanted ?maintain-social-presence ?talk)
              (then (revoke-closing-transition ?maintain-social-presence)))))
      (stage
        (when (or (not (stays-wanted ?maintain-social-presence ?talk)) (taking-leave ?talk)))
        (bind (outbids ?maintain-social-presence) ?outbidder)
        (effects
          (if (and (presented-lod) (in-talk @self ?talk) (other-participant-in ?talk))
              (then
                (flip (substantial ?outbidder)
                      (formulaic [] leave-taking excuse ?outbidder)
                      (formulaic [] leave-taking bye)): ?leave-taking
                (maintain-intent {@self intent {@self SAY ?leave-taking ?talk}})))))
      (stage
        (in-transition)
        (effects
          (clear-participant ?talk)
          (done-closing-transition ?maintain-social-presence)))))
  (and
    (try
      (lint-waive cacheable-read-in-when)
      (declare-utility fallback)
      (when (in-talk @self ?talk))
      (effects (maintain-proposal {@self DWELL (spatial @self space) (+ (time hour) 1)})))
    (try
      (lod presented)
      (lint-waive cacheable-read-in-when)
      (bind (what-focus ?talk) ?focus)
      (when (substantial ?focus))
      (effects (maintain-proposal {@self LOOK-AT ?focus})))
    (try
      (lod presented)
      (lint-waive cacheable-read-in-when)
      (bind (what-focus ?talk) ?focus)
      (when (and (substantial ?focus) (not (is-facing ?focus))))
      (effects (maintain-proposal {@self TURN-TO ?focus})))))
