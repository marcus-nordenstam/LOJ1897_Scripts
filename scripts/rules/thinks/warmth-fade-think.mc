; ----------------------------------------------------------------------------
; warmth-fade (think) - liking fades with long absence, and so does dislike: when @self has had no
; contact with a man for k-warmth-fade-days, the warmth band he holds for him has held as long, and
; it has not eased since they last dealt with each other, it eases one band toward neutral - adore to
; like, like to nothing, detest to dislike, dislike to nothing - and stops there until they deal with
; each other again (in-contact-within, funcs/friendship.mc). Care, esteem, trust, attraction and dread
; hold: they move only with what is lived. Taken once a month, over every man he feels for at once: a
; sociable man likes more men than one rule's activations may number.
; ----------------------------------------------------------------------------

(think warmth-fade
  (cooldown 1 m try-once)
  (cease-after-fire)
  (belief {@self name ?}
    (effects
      (for-each ?warmth (every {@self like|adore|dislike|detest ?})
        (bind ?warmth.target ?other)
        (if (and (is-a ?other [k human])
                 (none {@self drift-from ?other})
                 (>= (elapsed /days ?warmth) k-warmth-fade-days)
                 (not (in-contact-within ?other k-warmth-fade-days)))
            (then
              (ease-stance ?other [k warmth])
              (begin-belief {@self drift-from ?other}))))
      (for-each ?drift (every {@self drift-from ?})
        (if (in-contact-within ?drift.target (elapsed /days ?drift))
            (then (end-belief ?drift)))))))
