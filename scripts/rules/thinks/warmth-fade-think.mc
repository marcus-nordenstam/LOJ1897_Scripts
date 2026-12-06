; ----------------------------------------------------------------------------
; warmth-fade (think) - liking fades with long absence, and so does dislike: when @self has had no
; contact with a man for k-warmth-fade-days, the warmth band he holds for him has held as long, and
; it has not eased since they last dealt with each other, it eases one band toward neutral - adore to
; like, like to nothing, detest to dislike, dislike to nothing - and stops there until they deal with
; each other again (in-contact-within, funcs/friendship.mc). Care, esteem, trust, attraction and dread
; hold: they move only with what is lived.
; ----------------------------------------------------------------------------

(think warmth-fade
  (cooldown 1 m try-once)
  (and
    (try
      (role ?other {@self like|adore|dislike|detest ?other}:?warmth {?other isa [k human]}
                   -{@self drift-from ?other}
        (when (poll (>= (elapsed /days ?warmth) k-warmth-fade-days)
                    (not (in-contact-within ?other k-warmth-fade-days))))
        (effects
          (ease-stance ?other [k warmth])
          (begin-belief {@self drift-from ?other}))))
    (try
      (role ?other {@self drift-from ?other}:?drift
        (when (poll (in-contact-within ?other (elapsed /days ?drift))))
        (effects (end-belief ?drift))))))
