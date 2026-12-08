; The deception world's setups: each a no-arg func the bring-up calls right after the world's startup,
; at its start instant (Merlin docs/plans/setups_plan.md).

; (arc11-homes) - the Hamons' home and Matthew Vautrin's, each in a building apart from Wilbur's and the
; shared home's.
(define-func arc11-homes ()
  (spatial (spatial (cast bedroom) unit /env) building /env): ?a11h-his
  (spatial (spatial (cast friend) unit /env) building /env): ?a11h-other
  [(deception-own-home 1 ?a11h-his ?a11h-other) (deception-own-home 3 ?a11h-his ?a11h-other)])

(include "arcs/arc11.mc")
(include "arcs/feelings.mc")

; (lamplighter-home) - Elias Pirouet's home: the first of the two the world gives an arc's people.
(define-func lamplighter-home ()
  (nth 0 (arc11-homes)))

(include "arcs/lamplighter.mc")

(define-list setups
  arc11-setup "Arc 11: the morning after Silas Hamon killed the foreman in the tool shed"
  arc11-control-setup "Arc 11: the same morning, with no quarrel of Matthew Vautrin's to frame"
  arc11-player-setup "Arc 11: the same morning, the player a constable stood beside Silas Hamon"
  feelings-bereaved-setup "Feelings: Jack Dixon, not yet told that his brother Arthur is dead"
  feelings-bereaved-player-setup "Feelings: Jack Dixon, not yet told that his brother Arthur is dead - the player beside him"
  feelings-cold-killer-setup "Feelings: Wilbur Parker, a cold man, killed his cousin Silas Brennan last Sunday"
  feelings-cold-killer-player-setup "Feelings: Wilbur Parker, the cold killer - the player beside him"
  feelings-remorseful-killer-setup "Feelings: Wilbur Parker, a remorseful man, killed his cousin Silas Brennan last Sunday"
  feelings-remorseful-killer-player-setup "Feelings: Wilbur Parker, the remorseful killer - the player beside him"
  feelings-dislikes-you-player-setup "Feelings: Henry Marsh, a stranger who dislikes and distrusts the player - the player beside him"
  feelings-found-dead-setup "Feelings: Jack Dixon found Abel Martin, an acquaintance, dead ten minutes ago"
  feelings-found-dead-player-setup "Feelings: Jack Dixon found Abel Martin dead ten minutes ago - the player beside him"
  lamplighter-stranger-setup "Lamplighter: Elias Pirouet has just found a dead stranger in Cooper's Passage"
  lamplighter-stranger-player-setup "Lamplighter: Elias Pirouet has just found a dead stranger - the player beside him"
  lamplighter-acquaintance-setup "Lamplighter: Elias Pirouet has just found Walter Pike, an acquaintance, dead in Cooper's Passage"
  lamplighter-acquaintance-player-setup "Lamplighter: Elias Pirouet has just found Walter Pike dead - the player beside him"
  lamplighter-known-player-setup "Lamplighter: Elias Pirouet has just found Walter Pike dead, whom he takes the player to know - the player beside him")
