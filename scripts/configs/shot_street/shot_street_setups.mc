; The Shot_Street world's setups (Merlin docs/plans/setups_plan.md).

; (arc11-homes) - the Hamons' home and Matthew Vautrin's: the terrace's next two.
(define-func arc11-homes ()
  [(shot-street-home 3) (shot-street-home 4)])

(include "../dialogue/arcs/arc11.mc")

(define-list setups
  arc11-setup "Arc 11: the morning after Silas Hamon killed the foreman in the tool shed"
  arc11-control-setup "Arc 11: the same morning, with no quarrel of Matthew Vautrin's to frame"
  arc11-player-setup "Arc 11: the same morning, the player a constable stood beside Silas Hamon")
