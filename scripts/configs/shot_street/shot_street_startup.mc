; The bring-up of the Shot_Street world (shot_street_world.mc). The level's own houses are not lived in:
; the people live in a terrace the startup adds off Main Street, the first homes the startup's own, the
; rest the setups'.

(include "../gauntlets/gauntlet-helpers.mc")

(define-const k-shot-street-terrace-houses 3)
(define-const k-shot-street-clearance-m 15.0)
(define-const k-shot-street-radius-m 300.0)

; (shot-street-home ?n) - the (?n + 1)th home of the terrace.
(define-func shot-street-home (?n)
  (bind @nothing ?ssh-found)
  (bind 0 ?ssh-seen)
  (for-each ?ssh-house (env-entities [k rowhouse])
    (for-each ?ssh-unit (spatial ?ssh-house parts [k unit] /env)
      (if (eq ?ssh-seen ?n) (then (bind ?ssh-unit ?ssh-found)))
      (bind (+ ?ssh-seen 1) ?ssh-seen)))
  (check (substantial ?ssh-found))
  ?ssh-found)

(define-func shot-street-startup ()
  (seed_property)
  (name-land "St-Rêvier")
  (head (env-entities [k street])): ?main-street
  (build-terrace [k rowhouse] k-shot-street-terrace-houses ?main-street k-shot-street-clearance-m
                 k-shot-street-radius-m "Quarry Lane")
  (number-streets)
  (setup-cast witness (make-named-human (shot-street-home 0) [k female] [n Ada Burton]))
  (setup-cast constable (make-named-human (shot-street-home 1) [k male] [n Clement Aubin]))
  (setup-cast brother (make-named-human (shot-street-home 2) [k male] [n Pierre Le Maistre]))
  (initialize-minds))
