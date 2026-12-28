; The Shot_Street world's setups (Merlin docs/setups.md).
; The lamplighter's setups begin at nine in the evening, after nightfall, in place of the world's
; afternoon start.

; (arc11-homes) - the Hamons' home and Matthew Vautrin's: the terrace's next two.
(define-func arc11-homes ()
  [(shot-street-home 3) (shot-street-home 4)])

(include "../dialogue/arcs/arc11.mc")

; (lamplighter-home) - Elias Pirouet's home: the terrace's next.
(define-func lamplighter-home ()
  (shot-street-home 5))

; (lamplighter-killer-home) - the home of the man who killed in Cooper's Passage: the terrace has six, and
; this one is Matthew Vautrin's only in arc 11's setups, never run beside the lamplighter's.
(define-func lamplighter-killer-home ()
  (shot-street-home 4))

; (lamplighter-victim-home) - the home of the man found dead in Cooper's Passage: the Hamons' only in
; arc 11's setups, never run beside the lamplighter's.
(define-func lamplighter-victim-home ()
  (shot-street-home 3))

; (lamplighter-level-home ?n) - the (?n + 1)th of the level's own homes, past the terrace.
(define-func lamplighter-level-home (?n)
  (bind ?llh-home @nothing)
  (bind ?llh-seen 0)
  (for-each ?llh-unit (env-entities residential-unit)
    (if (not (is-a (spatial ?llh-unit building /env) rowhouse))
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

(include "../dialogue/arcs/lamplighter.mc")

(define-list setups
  arc11-setup "Arc 11: the morning after Silas Hamon killed the foreman in the tool shed"
  arc11-control-setup "Arc 11: the same morning, with no quarrel of Matthew Vautrin's to frame"
  arc11-player-setup "Arc 11: the same morning, the player a constable stood beside Silas Hamon"
  lamplighter-stranger-setup "Lamplighter: Elias Pirouet has just found a dead stranger in Cooper's Passage" "1897-01-24-21"
  lamplighter-stranger-player-setup "Lamplighter: Elias Pirouet has just found a dead stranger - the player beside him" "1897-01-24-21"
  lamplighter-acquaintance-setup "Lamplighter: Elias Pirouet has just found Walter Pike, an acquaintance, dead in Cooper's Passage" "1897-01-24-21"
  lamplighter-acquaintance-player-setup "Lamplighter: Elias Pirouet has just found Walter Pike dead - the player beside him" "1897-01-24-21"
  lamplighter-known-player-setup "Lamplighter: Elias Pirouet has just found Walter Pike dead, whom he takes the player to know - the player beside him" "1897-01-24-21"
  lamplighter-acquaintance-corner-setup "Lamplighter: Elias Pirouet has just found Walter Pike dead and stands at the corner of Bond Street and Cooper's Passage - the player by the tree up Bond Street" "1897-01-24-21"
  lamplighter-gambler-player-setup "Lamplighter: the night Walter Pike is found dead - the player beside Jacob Le Cornu, who played cards with him" "1897-01-24-21"
  lamplighter-friend-player-setup "Lamplighter: the night Walter Pike is found dead - the player beside Thomas Gallichan, his friend, in the pub" "1897-01-24-21"
  lamplighter-friend-knows-grievance-setup "Lamplighter: Walter Pike found dead, his friend Thomas Gallichan knowing Edwin Bowden humiliated by him" "1897-01-24-21")
