; ----------------------------------------------------------------------------
; catch-up ?friend - @self catches up with a friend or an acquaintance: tells him each piece of his news
; he does not know (news-for, funcs/talk.mc; unpresented, all of it in one line), then asks what is new
; with him - the say driver seeks him out and
; hails him for the first line unless they are talking already (drivers/say-driver.mc). Done when he has told it all and has the friend's reply; a friend who
; turns the hail down ends it /fail. The friend's answers and his own news are the general
; response's (drivers/respond-driver.mc). Proposed by catch-up-driver (drivers/catch-up-driver.mc).
; Like the hail it leads to, it is part of the activity the two take part in, else of the talk they
; talk in (hail-within, tasks/hail-task.mc).
; ----------------------------------------------------------------------------

(task {@self catch-up ?friend}:?catch-up
  (activity (hail-within ?friend))
  (belief-timeout 30 min)
  (construed-act social-act)
  (tar @excl [k human] @object)
  (lint-waive task-no-preparation)
  (success-cond (caught-up ?friend))
  (stable-or
    (try
      (lod presented)
      (when (not (empty (news-for ?friend))))
      (bind (head (news-for ?friend)) ?told)
      (effects
        (maintain-intent {@self intent {@self SAY (msg /utterable /tidings ?told) ?friend}})))
    (try
      (lod unpresented)
      (when (not (empty (news-for ?friend))))
      (bind (news-for ?friend) ?news-items)
      (effects
        (maintain-intent {@self intent {@self SAY (msg /utterable /tidings ?news-items) ?friend}})))
    (try
      (when (and (not (news-worth-telling ?friend))
                 (not (asked-news ?friend (what-talk @self)))))
      (effects (maintain-intent {@self intent {@self SAY (qs /utterable (news-for @self)) ?friend}})))))

; (asked-news ?friend ?talk) - @self has asked ?friend in ?talk what is new.
(define-func asked-news (?friend ?talk)
  (is-belief (news-asked ?friend ?talk)))

