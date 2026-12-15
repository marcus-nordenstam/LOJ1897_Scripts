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
  (tar @excl [k human] @object)
  (aux ?)
  (and
    (try
      (belief {@self inquire ?friend ? /succ /caused_by ?hear-news}
        (effects (set-outcome ?hear-news /succ))))
    (try
      (belief {@self inquire ?friend ? /fail /caused_by ?hear-news}
        (effects (set-outcome ?hear-news /fail))))
    (try
      (when (not (is-belief ?asked)))
      (effects (maintain-proposal {@self inquire ?friend (news-question)})))
    (try
      (belief {@self SAY ?said ?friend /succ /caused_by ?hear-news}:?SAY
        (when (eq (replied-to ?said) ?asked) (question-answered ?friend ?SAY))
        (effects (set-outcome ?hear-news /succ))))
    (try
      (belief {@self SAY ?said ?friend /succ /caused_by ?hear-news}:?SAY
        (when (eq (replied-to ?said) ?asked)
              (poll (not (question-answered ?friend ?SAY)) (unsubstantial (shared-talk ?friend))))
        (effects (set-outcome ?hear-news /fail))))
    (try
      (when (is-belief ?asked)
            (unsubstantial (any {@self SAY (formulaic [k ask-back-response]) ?friend /succ /caused_by ?hear-news})))
      (effects
        (bind (ask-back ?asked) ?said)
        (maintain-intent {@self intent {@self SAY ?said ?friend}})))))
