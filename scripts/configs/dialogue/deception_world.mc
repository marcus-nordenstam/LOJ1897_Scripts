; The deception test world (Merlin docs/plans/deception_cases.md, "How the arcs are tested"): the dialogue
; world's Sunday afternoon on the real clock, Wilbur Parker and the arcs' cast (deception_startup.mc). The
; errands that would take a man out of the house are inhibited, as in the dialogue world, so a cast man
; stood beside Wilbur finds him there; `@live` runs the rest of the town between the beats - talk,
; confiding, gossip - and what the cast do on their own happens.

(include "deception_startup.mc")
(include "setups.mc")

(define-list config
  seeds 4242
  start "1700-01-24-15"
  end "1700-12-31"
  clock real
  fps 30
  presented interviewee
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup deception-startup
  inhibit classify-wealth
          want-read-mail-driver want-drink-driver idle-go-home-driver sleep-driver want-putter-driver
          feel-charitable-driver want-worship-driver want-attend-guest-driver
          want-eat-out-pub-driver want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver)
