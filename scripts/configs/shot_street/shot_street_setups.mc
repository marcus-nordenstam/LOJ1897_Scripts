; The Shot_Street world's setups (Merlin docs/plans/setups_plan.md).

; (arc11-homes) - the Hamons' home and Matthew Vautrin's: the terrace's next two.
(define-func arc11-homes ()
  [(shot-street-home 3) (shot-street-home 4)])

(include "../dialogue/arcs/arc11.mc")

; (lamplighter-home) - Elias Pirouet's home: the terrace's next.
(define-func lamplighter-home ()
  (shot-street-home 5))

(include "../dialogue/arcs/lamplighter.mc")

(define-list setups
  arc11-setup "Arc 11: the morning after Silas Hamon killed the foreman in the tool shed"
  arc11-control-setup "Arc 11: the same morning, with no quarrel of Matthew Vautrin's to frame"
  arc11-player-setup "Arc 11: the same morning, the player a constable stood beside Silas Hamon"
  lamplighter-stranger-setup "Lamplighter: Elias Pirouet has just found a dead stranger in Cooper's Passage"
  lamplighter-stranger-player-setup "Lamplighter: Elias Pirouet has just found a dead stranger - the player beside him"
  lamplighter-acquaintance-setup "Lamplighter: Elias Pirouet has just found Walter Pike, an acquaintance, dead in Cooper's Passage"
  lamplighter-acquaintance-player-setup "Lamplighter: Elias Pirouet has just found Walter Pike dead - the player beside him"
  lamplighter-known-player-setup "Lamplighter: Elias Pirouet has just found Walter Pike dead, whom he takes the player to know - the player beside him"
  lamplighter-acquaintance-corner-setup "Lamplighter: Elias Pirouet has just found Walter Pike dead and stands at the corner of Bond Street and Cooper's Passage - the player by the tree up Bond Street")
