; The town living by itself. How long, on which seeds and on which clock is the run's to say.

(define-setup town
  label "The town, from the new year of 1700"
  level "Theatres/S_Marcus_MiniTown.gr-scene"
  start "1700-01-01"
  make town-startup)

(define-setup town-with-player
  label "The town, from the new year of 1700, the first founder the player"
  level "Theatres/S_Marcus_MiniTown.gr-scene"
  start "1700-01-01"
  presented player
  make town-real-startup)
