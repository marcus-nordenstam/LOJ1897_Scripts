; The deception world's setups: each a no-arg func the bring-up calls right after the world's startup,
; at its start instant (Merlin docs/plans/setups_plan.md).

; (arc11-homes) - the Hamons' home and Matthew Vautrin's, each in a building apart from Wilbur's and the
; shared home's.
(define-func arc11-homes ()
  (spatial (spatial (cast bedroom) unit /env) building /env): ?a11h-his
  (spatial (spatial (cast friend) unit /env) building /env): ?a11h-other
  [(deception-own-home 1 ?a11h-his ?a11h-other) (deception-own-home 3 ?a11h-his ?a11h-other)])

(include "arcs/arc11.mc")

(define-list setups
  arc11-setup "Arc 11: the morning after Silas Hamon killed the foreman in the tool shed"
  arc11-control-setup "Arc 11: the same morning, with no quarrel of Matthew Vautrin's to frame"
  arc11-player-setup "Arc 11: the same morning, the player a constable stood beside Silas Hamon")
