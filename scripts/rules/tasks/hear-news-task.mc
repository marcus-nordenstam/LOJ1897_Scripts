; ----------------------------------------------------------------------------
; hear-news ?friend ?asked - @self hears a friend's news. ?asked is @nothing, and he asks him "What is
; new?" (news-question, funcs/talk.mc): asking is the inquiry (tasks/inquire-task.mc), and it succeeds
; when the friend has answered. Or ?asked is the friend's own "What is new?" that @self has just answered
; with his news, and he asks back, "And you?" (ask-back), said as his reply to it: it succeeds when the
; friend has answered that line, and fails when their talk is over unanswered. Proposed by catch-up (its
; first step, tasks/catch-up-task.mc) and by respond (the ask-back after his answer,
; tasks/respond-task.mc).
; ----------------------------------------------------------------------------

(task {@self hear-news ?friend ?asked}:?hear-news
  (belief-timeout 30 min)
  (tar @excl ^human)
  (aux ?)
  (and
    (try
      (belief {@self inquire ?friend ? /succ /(caused-by ?hear-news)}
        (effects (set-outcome ?hear-news /succ))))
    (try
      (belief {@self inquire ?friend ? /fail /(caused-by ?hear-news)}
        (effects (set-outcome ?hear-news /fail))))
    (try
      (belief (not (is-belief ?asked)))
      (effects (maintain-proposal {@self inquire ?friend (news-question)})))
    (try
      (belief {@self SAY ?said ?friend /succ /(caused-by ?hear-news)}:?SAY
        (belief (awaited-news-line ?said ?asked) (question-answered ?friend ?SAY))
        (effects (set-outcome ?hear-news /succ))))
    (try
      (belief {@self SAY ?said ?friend /succ /(caused-by ?hear-news)}:?SAY
        (belief (awaited-news-line ?said ?asked)
                (not (question-answered ?friend ?SAY))
                (unsubstantial (shared-talk ?friend)))
        (effects (set-outcome ?hear-news /fail))))
    (try
      (belief {@self SAY ?said ?friend /succ /(caused-by ?hear-news)}:?SAY
        (belief (awaited-news-line ?said ?asked)
                (not (question-answered ?friend ?SAY))
                (substantial (shared-talk ?friend)))
        (wait-on ?friend SAY k-answer-minutes min)))
    (try
      (belief (is-belief ?asked) (told-me-news ?friend))
      (effects (set-outcome ?hear-news /succ)))
    (try
      (belief (is-belief ?asked)
              (not (told-me-news ?friend))
              (unsubstantial (any {@self SAY (formulaic ask-back-response) ?friend /succ /(caused-by ?hear-news)})))
      (effects
        (bind ?said (ask-back ?asked))
        (maintain-intent {@self intent {@self SAY ?said ?friend}})))))

; (awaited-news-line ?said ?asked) - ?said is the line whose answer a hear-news waits on: its "What is new?"
; when it asks one (?asked @nothing), else its "And you?", said in reply to ?asked.
(define-func (awaited-news-line ?said ?asked)
  (flip (is-belief ?asked) (eq (replied-to ?said) ?asked) (news-asked ?said)))
