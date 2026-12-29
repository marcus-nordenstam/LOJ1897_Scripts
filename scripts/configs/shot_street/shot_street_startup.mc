; The bring-up of the Shot_Street world (shot_street_world.mc). The people live in
; the level's duplexes, the first homes the startup's own, the rest the setups'.

(include "../gauntlets/gauntlet-helpers.mc")

; (shot-street-home ?n) - the (?n + 1)th home in the level's duplexes.
(define-func shot-street-home (?n)
  (bind ?ssh-found @nothing)
  (bind ?ssh-seen 0)
  (for-each ?ssh-house (env-entities duplex)
    (for-each ?ssh-unit (spatial ?ssh-house parts residential-unit /env)
      (if (eq ?ssh-seen ?n) (then (bind ?ssh-found ?ssh-unit)))
      (bind ?ssh-seen (+ ?ssh-seen 1))))
  (check (substantial ?ssh-found))
  ?ssh-found)

(define-func shot-street-startup ()
  (seed-property)
  (name-land "St-Rêvier")
  (setup-cast witness (make-named-human (shot-street-home 0) female [n Ada Burton]))
  (setup-cast constable (make-named-human (shot-street-home 1) male [n Clement Aubin]))
  (setup-cast brother (make-named-human (shot-street-home 2) male [n Pierre Le Maistre]))
  (initialize-minds))
