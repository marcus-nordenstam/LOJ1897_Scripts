; The town living by itself. How long, on which seeds and on which clock is the run's to say.

(define-setup town
  label "The town, from the new year of 1700"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  make town-startup)

(define-setup town-with-player
  label "The town, from the new year of 1700, the first founder the player"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  presented player
  make town-real-startup)
