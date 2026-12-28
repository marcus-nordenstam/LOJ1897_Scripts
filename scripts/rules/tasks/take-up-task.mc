; ----------------------------------------------------------------------------
; take-up ?partner - @self takes up the hail ?partner made to him: the two of them are in the talk
; the hail was made in, @self's own when he was in one (funcs/talk.mc), and his answer is on its
; record of him (add-hailed-participant).
; An act a talk allows, it is a part of the deepest activity allowing it that he and ?partner
; take part in (part-of, funcs/activities.mc): a hail filed into his own talk makes ?partner one of
; its participants, so taking it up is part of that talk; one made within the wedding or his shift is
; part of it; a hail from outside competes with what he is doing. It is PREPARATION for his part in the talk, proposed by
; answer-hail-driver (drivers/answer-hail-driver.mc) beside the refusals, one verbal act with them
; and the hail (exclusive-group verbal-act), so a man with something keener going turns the hail
; down instead (tasks/turn-down-task.mc). It runs on his mouth alone, the response's, and he is in the
; talk while he sees the others in it (thinks/talk-over-think.mc). A hail is always answered, one way
; or the other. Inside an activity he and ?partner take part in it is a part of it like any other: a
; bite running when he answers ends first and his line waits the seconds it has left (the suspend
; rule, CLAUDE.md). A hail from outside competes with what he is doing, and a keener act turns it
; down (drivers/busy-decline-driver.mc).
; HOW IT OPENS (opening-transition), in transition from its start: begun, it is finished whatever
; his proposer does. He gives the response the opening asks for, then takes ?partner in, and the
; transition holds until ?partner is in the talk with him: a hail taken up is a talk both are in.
; ?partner's hail ended by then leaves nothing to take up, and ?partner's talk full by then has no seat for him:
; either fails the take-up.
; ----------------------------------------------------------------------------

(task {@self take-up ?partner}:?take-up
  (try-again-after 10 min)
  (belief-timeout 15 min)
  (construed-act social-act)
  (exclusive-group verbal-act)
  (tar @excl ^human)
  (flags preparatory)
  (success-cond (in-same-talk @self ?partner))
  (opening-transition
    (give-up 2 min)
    (sequence
      (stage
        (wait-on ?partner SAY k-hail-answer-minutes min)
        (belief (or (is-belief (hail-line ?partner @self)) (unsubstantial (hail-talk ?partner @self))))
        (effects
          (bind ?opening (hail-line ?partner @self))
          (if (is-belief ?opening)
              (then
                (bind ?response (as-reply-to (hail-response ?opening.target) ?opening))
                (maintain-intent {@self intent {@self SAY ?response ?partner}})))))
      (stage
        (bind ?talk (hail-talk ?partner @self))
        (effects
          (note-talk-within ?talk (act-activity ?take-up))
          (if (add-hailed-participant ?partner ?take-up)
              (then (set-hail-state ?partner taken))
              (else
                (set-hail-state ?partner turned-down)
                (set-outcome ?take-up /fail)))))
      (stage
        (belief (substantial (bb-public-any ?talk bbk-roster ?partner)))
        (effects (done-opening-transition ?take-up)))))
  (try (effects (set-outcome ?take-up /succ))))
