; ----------------------------------------------------------------------------
; take-up ?partner - @self takes up the hail ?partner made to him: the two of them are in the talk
; the hail was made in, @self's own when he was in one (funcs/talk.mc), and his answer is on its
; record of him (add-hailed-participant).
; Entering a talk is its own category, enter-talk, within the talk the two talk in (talk-with):
; a talk of his hosts it only when it is that one, so taking up a hail into another talk competes
; with his part in his own. It is PREPARATION for his part in the talk, proposed by
; answer-hail-driver (drivers/answer-hail-driver.mc) beside the refusals, one verbal act with them
; and the hail (exclusive-group verbal-act), so a man with something keener going turns the hail
; down instead (tasks/turn-down-task.mc). IT TAKES HIS LEGS, though it walks nowhere: joining a talk
; gives his legs to his part in it, which keeps his place there (tasks/take-talk-spot-task.mc), so a take-up
; competes with whatever runs on his legs and is outbid by anything keener there - a man on an errand
; keener than the talk turns the hail down, a refusal taking no legs, and never holds a part his
; conversation cannot keep. A hail is always answered, one way or the other. Once in it, his part there
; is what he says and how he leaves (drivers/stay-in-talk-driver.mc).
; HOW IT OPENS (opening-transition), in transition from its start: begun, it is finished whatever
; his proposer does. He gives the response the opening asks for, then takes ?partner in, and the
; transition holds until ?partner is in the talk with him: a hail taken up is a talk both are in.
; ?partner's hail ended by then leaves nothing to take up, and ?partner's talk full by then has no seat for him:
; either fails the take-up.
; ----------------------------------------------------------------------------

(task {@self take-up ?partner}:?take-up
  (belief-timeout 15 min)
  (construed-act social-act)
  (exclusive-group verbal-act)
  (motor legs-motor)
  (category enter-talk (scope (talk-with ?partner)))
  (tar @excl [k human] @object)
  (flags preparatory)
  (success-cond (in-same-talk @self ?partner))
  (opening-transition
    (give-up 2 min)
    (sequence
      (stage
        (when (or (is-belief (hail-line ?partner @self)) (unsubstantial (hail-talk ?partner @self))))
        (effects
          (bind (hail-line ?partner @self) ?opening)
          (if (is-belief ?opening)
              (then
                (bind (as-reply-to (hail-response ?opening.target) ?opening) ?response)
                (maintain-intent {@self intent {@self SAY ?response ?partner}})))))
      (stage
        (bind (hail-talk ?partner @self) ?talk)
        (effects
          (if (add-hailed-participant ?partner ?take-up)
              (then (set-hail-state ?partner taken))
              (else
                (set-hail-state ?partner turned-down)
                (set-outcome ?take-up /fail)))))
      (stage
        (when (substantial (bb-public-any ?talk bbk-roster ?partner)))
        (effects (done-opening-transition ?take-up)))))
  (try (effects (set-outcome ?take-up /succ))))
