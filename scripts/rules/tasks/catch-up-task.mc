; ----------------------------------------------------------------------------
; catch-up ?friend - @self catches up with a friend: first he hears his news, asking him "What is new?"
; (tasks/hear-news-task.mc), then he tells him his own (tasks/tell-news-task.mc) - as his answer when the
; friend asks him back, never unasked: with no ask-back for k-talk-lull-minutes after he heard his news he
; gives up, and what he did not tell is still news for him at their next meeting (news-for, funcs/talk.mc).
; The say driver seeks the friend out and hails him for the question unless they are talking already
; (drivers/say-driver.mc). Proposed by catch-up-driver (drivers/catch-up-driver.mc).
; ----------------------------------------------------------------------------

(task {@self catch-up ?friend}:?catch-up
  (belief-timeout 30 min)
  (construed-act social-act chat-act)
  (tar @excl ^human)
  (lint-waive task-no-preparation)
  (and
    (sequence
      (stage
        (effects
          (if (unsubstantial (any {@self hear-news ?friend ? /succ /(caused-by ?catch-up)}))
              (then (maintain-proposal {@self hear-news ?friend @nothing})))))
      (stage
        (bind (any /most-substantial {@self hear-news ?friend ? /succ /(caused-by ?catch-up)}) ?heard)
        (bind (asked-back-by ?friend ?heard) ?asked)
        (effects (maintain-proposal {@self tell-news ?friend ?asked}))))
    (try
      (belief {@self tell-news ?friend ? /succ /(caused-by ?catch-up)}
        (effects (set-outcome ?catch-up /succ))))
    (try
      (belief {@self hear-news ?friend ? /fail /(caused-by ?catch-up)}
        (effects (set-outcome ?catch-up /fail))))
    (try
      (belief {@self hear-news ?friend ? /succ /(caused-by ?catch-up)}:?hear-news
        (when (poll (and (not (is-belief (asked-back-by ?friend ?hear-news)))
                         (>= (elapsed /seconds /float ?hear-news) (* 60.0 k-talk-lull-minutes)))))
        (effects (set-outcome ?catch-up /fail))))))
