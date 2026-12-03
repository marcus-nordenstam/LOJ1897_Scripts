; ----------------------------------------------------------------------------
; catch-up ?friend - @self catches up with a friend or an acquaintance: tells him each piece of his news
; he does not know (news-for, funcs/talk.mc; unpresented, all of it in one line), then asks what is new
; with him - the say driver seeks him out and
; hails him for the first line unless they are talking already (drivers/say-driver.mc). Done when he has told it all and has the friend's reply; a friend who
; turns the hail down ends it /fail. The friend's answers and his own news are the general
; response's (drivers/respond-driver.mc). Proposed by catch-up-driver (drivers/catch-up-driver.mc).
; ----------------------------------------------------------------------------

(task {@self catch-up ?friend}:?catch-up
  (exclusive-group pursuit)
  (belief-timeout 30 min)
  (construed-act social-act)
  (tar @excl [k human] @object)
  (lint-waive task-no-preparation)
  (success-cond (caught-up ?friend))
  (stable-or
    ; One activation per piece of news, so a piece told, or no longer true, is a withdrawn tell; the
    ; piece that earns most told first (told-worth, funcs/secrets.mc).
    (try
      (lod presented)
      (belief ?news {@self news ?told}:?news
                  (speech-worthy ?told ?friend)
                  (select (score (told-worth [?told] ?friend)) (policy argmax))
        (effects
          (maintain-intent {@self intent {@self SAY (msg /utterable /tidings [] ?told) ?friend}}))))
    (try
      (lod unpresented)
      (belief-list ?news-items {@self news ?told}:?news
                   (speech-worthy ?told ?friend)
        (effects
          (maintain-intent {@self intent {@self SAY (msg /utterable /tidings [] ?news-items.target) ?friend}}))))
    (try
      (when (and (not (news-worth-telling ?friend))
                 (not (asked-news ?friend (what-talk @self)))))
      (effects (maintain-intent {@self intent {@self SAY (qs /utterable [] (news-for @self)) ?friend}})))))

; (asked-news ?friend ?talk) - @self has asked ?friend in ?talk what is new.
(define-func asked-news (?friend ?talk)
  (is-belief (news-asked ?friend ?talk)))

; (news-worth-telling ?friend) - @self has news ?friend has not been told that earns something told to him
; (told-worth): what the presented telling picks from. With none, he asks what is new with him instead.
(define-func news-worth-telling (?friend)
  (bind @false ?worth)
  (for-each ?news (every {@self news ?})
    (if (and (speech-worthy ?news.target ?friend) (> (told-worth [?news.target] ?friend) 0.0))
        (then (bind @true ?worth) (break))))
  ?worth)
