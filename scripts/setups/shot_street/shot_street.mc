; The setups of the street of the Demo_Lamplighter level: arc 11 on a Sunday afternoon, the lamplighter's from
; nine in the evening, after nightfall. The people live in the level's duplexes, whose six homes the two stories
; share: no setup makes both.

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

; (street-founded) - the street as every setup of it begins.
(define-func street-founded ()
  (seed-property)
  (name-land "St-Rêvier"))

; (street-arc11-founded) - the street with the three people arc 11 finds there.
(define-func street-arc11-founded ()
  (street-founded)
  (setup-cast witness (make-named-human (shot-street-home 0) female [n Ada Burton]))
  (setup-cast constable (make-named-human (shot-street-home 1) male [n Clement Aubin]))
  (setup-cast brother (make-named-human (shot-street-home 2) male [n Pierre Le Maistre]))
  (initialize-minds))

; (street-arc11-homes) - the Hamons' home and Matthew Vautrin's: the duplexes' next two.
(define-func street-arc11-homes ()
  [(shot-street-home 3) (shot-street-home 4)])

; (lamplighter-home) - Elias Pirouet's home: the duplexes' last.
(define-func lamplighter-home ()
  (shot-street-home 5))

; (lamplighter-killer-home) - the home of the man who killed in Cooper's Passage: the duplexes hold six, and
; this one is Matthew Vautrin's only in arc 11's setups, never run beside the lamplighter's.
(define-func lamplighter-killer-home ()
  (shot-street-home 4))

; (lamplighter-victim-home) - the home of the man found dead in Cooper's Passage: the Hamons' only in
; arc 11's setups, never run beside the lamplighter's.
(define-func lamplighter-victim-home ()
  (shot-street-home 3))

; (lamplighter-level-home ?n) - the (?n + 1)th of the level's homes outside its duplexes.
(define-func lamplighter-level-home (?n)
  (bind ?llh-home @nothing)
  (bind ?llh-seen 0)
  (for-each ?llh-unit (env-entities residential-unit)
    (if (not (is-a (spatial ?llh-unit building /env) duplex))
        (then (if (eq ?llh-seen ?n) (then (bind ?llh-home ?llh-unit)))
              (bind ?llh-seen (+ ?llh-seen 1)))))
  (check (substantial ?llh-home))
  ?llh-home)

; (lamplighter-former-fiancee-home) - the home of the woman the killer was engaged to.
(define-func lamplighter-former-fiancee-home ()
  (lamplighter-level-home 0))

; (lamplighter-gambler-home ?n) - the home of the ?nth of the two men who played cards with the killer and
; his victim, from 0.
(define-func lamplighter-gambler-home (?n)
  (lamplighter-level-home (+ 1 ?n)))

; (lamplighter-friend-home) - the home of the victim's friend.
(define-func lamplighter-friend-home ()
  (lamplighter-level-home 3))

(define-func make-street-arc11 ()
  (street-arc11-founded)
  (arc11-setup (street-arc11-homes)))

(define-setup street-arc11
  label "Arc 11: the morning after Silas Hamon killed the foreman in the tool shed, on Shot Street"
  level "Theatres/Demo_Lamplighter.gr-scene"
  start "1700-01-24-15"
  presented witness
  inhibit errands quiet-house
  make make-street-arc11)

(define-func make-street-arc11-control ()
  (street-arc11-founded)
  (arc11-control-setup (street-arc11-homes)))

(define-setup street-arc11-control
  label "Arc 11: the same morning, with no quarrel of Matthew Vautrin's to frame, on Shot Street"
  level "Theatres/Demo_Lamplighter.gr-scene"
  start "1700-01-24-15"
  presented witness
  inhibit errands quiet-house
  make make-street-arc11-control)

(define-func make-street-arc11-player ()
  (street-arc11-founded)
  (arc11-player-setup (street-arc11-homes)))

(define-setup street-arc11-player
  label "Arc 11: the same morning, the player a constable stood beside Silas Hamon, on Shot Street"
  level "Theatres/Demo_Lamplighter.gr-scene"
  start "1700-01-24-15"
  presented witness
  inhibit errands quiet-house
  make make-street-arc11-player)

(define-func make-lamplighter-stranger ()
  (street-founded)
  (lamplighter-stranger-setup))

(define-setup lamplighter-stranger
  label "Lamplighter: Elias Pirouet has just found a dead stranger in Cooper's Passage"
  level "Theatres/Demo_Lamplighter.gr-scene"
  start "1897-01-24-21"
  presented lamplighter
  inhibit errands quiet-house
  make make-lamplighter-stranger)

(define-func make-lamplighter-stranger-player ()
  (street-founded)
  (lamplighter-stranger-player-setup))

(define-setup lamplighter-stranger-player
  label "Lamplighter: Elias Pirouet has just found a dead stranger - the player beside him"
  level "Theatres/Demo_Lamplighter.gr-scene"
  start "1897-01-24-21"
  presented lamplighter
  inhibit errands quiet-house
  make make-lamplighter-stranger-player)

(define-func make-lamplighter-acquaintance ()
  (street-founded)
  (lamplighter-acquaintance-setup))

(define-setup lamplighter-acquaintance
  label "Lamplighter: Elias Pirouet has just found Walter Pike, an acquaintance, dead in Cooper's Passage"
  level "Theatres/Demo_Lamplighter.gr-scene"
  start "1897-01-24-21"
  presented lamplighter
  inhibit errands quiet-house
  make make-lamplighter-acquaintance)

(define-func make-lamplighter-acquaintance-player ()
  (street-founded)
  (lamplighter-acquaintance-player-setup))

(define-setup lamplighter-acquaintance-player
  label "Lamplighter: Elias Pirouet has just found Walter Pike dead - the player beside him"
  level "Theatres/Demo_Lamplighter.gr-scene"
  start "1897-01-24-21"
  presented lamplighter
  inhibit errands quiet-house
  make make-lamplighter-acquaintance-player)

(define-func make-lamplighter-known-player ()
  (street-founded)
  (lamplighter-known-player-setup))

(define-setup lamplighter-known-player
  label "Lamplighter: Elias Pirouet has just found Walter Pike dead, whom he takes the player to know - the player beside him"
  level "Theatres/Demo_Lamplighter.gr-scene"
  start "1897-01-24-21"
  presented lamplighter
  inhibit errands quiet-house
  make make-lamplighter-known-player)

(define-func make-lamplighter-acquaintance-corner ()
  (street-founded)
  (lamplighter-acquaintance-corner-setup))

(define-setup lamplighter-acquaintance-corner
  label "Lamplighter: Elias Pirouet has just found Walter Pike dead and stands at the corner of Bond Street and Cooper's Passage - the player by the tree up Bond Street"
  level "Theatres/Demo_Lamplighter.gr-scene"
  start "1897-01-24-21"
  presented lamplighter
  inhibit errands quiet-house
  make make-lamplighter-acquaintance-corner)

(define-func make-lamplighter-gambler-player ()
  (street-founded)
  (lamplighter-gambler-player-setup))

(define-setup lamplighter-gambler-player
  label "Lamplighter: the night Walter Pike is found dead - the player beside Jacob Le Cornu, who played cards with him"
  level "Theatres/Demo_Lamplighter.gr-scene"
  start "1897-01-24-21"
  presented gambler
  inhibit errands quiet-house
  make make-lamplighter-gambler-player)

(define-func make-lamplighter-friend-player ()
  (street-founded)
  (lamplighter-friend-player-setup))

(define-setup lamplighter-friend-player
  label "Lamplighter: the night Walter Pike is found dead - the player beside Thomas Gallichan, his friend, in the pub"
  level "Theatres/Demo_Lamplighter.gr-scene"
  start "1897-01-24-21"
  presented victim-friend
  inhibit errands quiet-house
  make make-lamplighter-friend-player)

(define-func make-lamplighter-friend-knows-grievance ()
  (street-founded)
  (lamplighter-friend-knows-grievance-setup))

(define-setup lamplighter-friend-knows-grievance
  label "Lamplighter: Walter Pike found dead, his friend Thomas Gallichan knowing Edwin Bowden humiliated by him"
  level "Theatres/Demo_Lamplighter.gr-scene"
  start "1897-01-24-21"
  presented lamplighter
  inhibit errands quiet-house
  make make-lamplighter-friend-knows-grievance)
