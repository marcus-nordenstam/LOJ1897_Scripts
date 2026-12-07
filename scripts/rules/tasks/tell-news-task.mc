; ----------------------------------------------------------------------------
; tell-news ?friend ?asked - @self tells a friend his news, as his answer to the friend's line ?asked that
; asks it, "What is new?" or "And you?" (asks-news, funcs/talk.mc): all of it since he last told him his
; news (news-for), or "Nothing much" when he has none. It is how a man tells his news, and only when asked. Proposed by catch-up (its second step,
; once the friend asks him back, tasks/catch-up-task.mc) and by respond (his answer to the question,
; tasks/respond-task.mc); it succeeds when the answer is said.
; ----------------------------------------------------------------------------

(task {@self tell-news ?friend ?asked}:?tell-news
  (belief-timeout 15 min)
  (tar @excl [k human] @object)
  (aux ?)
  (and
    (try
      (belief {@self SAY ?said ?friend /succ /caused_by ?tell-news}
        (when (eq (replied-to ?said) ?asked))
        (effects (set-outcome ?tell-news /succ))))
    (try
      (effects
        (bind (as-reply-to (answer-to (qs /utterable (news-for ?friend)) ?friend) ?asked) ?said)
        (maintain-intent {@self intent {@self SAY ?said ?friend}})))))
