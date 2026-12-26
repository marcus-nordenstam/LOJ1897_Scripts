; The Shot_Street world: the street of the Demo_Lamplighter level on the dialogue worlds' Sunday
; afternoon, on the real clock. Its startup names the land, adds a terrace of row houses on a lane off
; Main Street and makes the people its setups share; the arcs' own people are their setups'
; (shot_street_setups.mc).

(include "shot_street_startup.mc")
(include "shot_street_setups.mc")

(define-list config
  seeds 4242
  start "1700-01-24-15"
  end "1897-12-31"
  clock real
  fps 30
  presented witness
  level "Theatres/Demo_Lamplighter.grs"
  startup shot-street-startup
  inhibit want-convey-driver convey-corpse classify-wealth
          want-read-mail-driver want-drink-driver idle-go-home-driver sleep-driver want-putter-driver
          feel-charitable-driver want-worship-driver want-attend-guest-driver
          want-eat-out-pub-driver want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver)
