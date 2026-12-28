; ----------------------------------------------------------------------------
; catch-up ?friend - @self catches up with a friend: first he hears his news, asking him "What is new?"
; (tasks/hear-news-task.mc), then the friend asks him back and he answers with his own, as he answers any
; question (tasks/respond-task.mc), never unasked. He is caught up with him once he has no news left for him
; (has-news-for, funcs/talk.mc). With no ask-back for k-talk-lull-minutes after he heard his news he gives up,
; and what he did not tell is still news for him at their next meeting.
; The say driver seeks the friend out and hails him for the question unless they are talking already
; (drivers/say-driver.mc). Proposed by catch-up-driver (drivers/catch-up-driver.mc).
; ----------------------------------------------------------------------------

(task {@self catch-up ?friend}:?catch-up
  (belief-timeout 30 min)
  (construed-act social-act chat-act)
  (tar @excl ^human)
  (success-cond (not (has-news-for ?friend)))
  (lint-waive task-no-preparation)
  (and
    (try
      (belief (unsubstantial (any {@self hear-news ?friend ? /succ /(caused-by ?catch-up)})))
      (effects (maintain-proposal {@self hear-news ?friend @nothing})))
    (try
      (belief {@self hear-news ?friend ? /succ /(caused-by ?catch-up)}:?hear-news
        (belief (not (is-belief (asked-back-by ?friend ?hear-news))))
        (wait-on ?friend SAY k-answer-minutes min)))
    (try
      (belief {@self hear-news ?friend ? /succ /(caused-by ?catch-up)}:?hear-news
        (belief (not (is-belief (asked-back-by ?friend ?hear-news))))
        (when (>= (elapsed /seconds /float ?hear-news) (* 60.0 k-talk-lull-minutes)))
        (effects (set-outcome ?catch-up /fail))))))
