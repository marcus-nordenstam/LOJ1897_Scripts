; ----------------------------------------------------------------------------
; catch-up ?friend - @self catches up with a friend: hails him unless they are talking already,
; tells him each piece of his news he does not know (news-for, funcs/talk.mc), then asks
; what is new with him. Done when he has told it all and has the friend's reply; a friend who
; turns the hail down ends it /fail. The friend's answers and his own news are the general
; response's (drivers/respond-driver.mc). Proposed by catch-up-driver (drivers/catch-up-driver.mc).
; ----------------------------------------------------------------------------

(task {@self catch-up ?friend}:?catch-up
  (belief-timeout 30 min)
  (construed-act social-act)
  (tar @excl [k human] @object)
  (lint-waive task-no-preparation)
  (category social (scope (talk-between ?friend)))
  (hosts reply enter-talk)
  (success-cond (caught-up ?friend))
  (stable-or
    (try
      (lod unpresented)
      (when (unsubstantial (news-for ?friend)))
      (effects (set-outcome ?catch-up /succ)))
    (try
      (when (not (in-same-talk @self ?friend)) (poll (claim-hailable ?friend)))
      (effects (maintain-proposal {@self hail ?friend})))
    ; One activation per piece of news, so a piece told, or no longer true, is a withdrawn tell.
    (try
      (lod presented)
      (belief ?news {@self news ?told}:?news
                  (speech-worthy ?told ?friend)
                  (select (policy first-match))
        (when (in-same-talk @self ?friend))
        (effects
          (maintain-intent {@self intent {@self SAY (msg /utterable /tidings [] ?told) ?friend}}))))
    (try
      (lod unpresented)
      (belief-list ?news-items {@self news ?told}:?news
                   (speech-worthy ?told ?friend)
        (when (in-same-talk @self ?friend))
        (effects
          (maintain-intent {@self intent {@self SAY (msg /utterable /tidings [] ?news-items.target) ?friend}}))))
    (try
      (lod presented)
      (when (and (in-same-talk @self ?friend)
                 (unsubstantial (news-for ?friend))
                 (not (asked-news ?friend (what-talk @self)))))
      (effects (maintain-intent {@self intent {@self SAY (qs /utterable [] (news-for @self)) ?friend}})))))
