; ----------------------------------------------------------------------------
; take-up ?partner - @self takes up the hail ?partner made to him from outside any talk @self is
; in: the two of them are in the talk the hail was made in (funcs/talk.mc), and his answer is on
; its record of him (take-up-into). He first gives the response the opening
; asks for.
; Entering a talk is its own category, enter-talk, within the talk the two would talk in
; (talk-between): a talk of his hosts it only when it is that one, so taking up a hail into another
; talk competes with his part in his own. It is PREPARATION for his part in the talk, proposed by
; answer-hail-driver (drivers/answer-hail-driver.mc) beside the refusals it shares the hail-answer
; group with, so a man with something keener going turns the hail down instead
; (tasks/turn-down-task.mc). Once in it, his part there is what he says and how he leaves
; (drivers/stay-in-talk-driver.mc). ?partner's hail ended by then leaves nothing to take up, and
; ?partner's talk full by then has no seat for him: either fails the take-up.
; ----------------------------------------------------------------------------

(task {@self take-up ?partner}:?take-up
  (belief-timeout 15 min)
  (construed-act social-act)
  (exclusive-group hail-answer)
  (category enter-talk (scope (talk-between ?partner)))
  (hosts reply)
  (tar @excl [k human] @object)
  (preparatory)
  (and
    (sequence
      (stage
        (when (is-belief (hail-line ?partner @self)))
        (effects
          (bind (hail-line ?partner @self) ?opening)
          (bind (as-reply-to (hail-response ?opening.target) ?opening) ?response)
          (maintain-intent {@self intent {@self SAY ?response ?partner}})))
      (stage
        (effects
          (if (take-up-into ?partner ?take-up)
              (then
                (set-hail-state ?partner taken)
                (set-outcome ?take-up /succ))
              (else
                (set-hail-state ?partner turned-down)
                (set-outcome ?take-up /fail))))))))
