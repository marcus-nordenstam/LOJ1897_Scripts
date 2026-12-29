; The deception test world with Wilbur's household at home (deception_startup.mc): deception_world, with
; his wife Annie and his son Ned living under his roof, for the arcs of his marriage and his son (Merlin
; docs/plans/deception_cases.md, arcs 2 and 3). The errands that would take a man out of the house are
; inhibited, as in the dialogue world, so a cast man stood beside Wilbur finds him there; `@live` runs
; the rest of the town between the beats - talk, confiding, gossip - and what the cast do on their own
; happens.

(include "deception_startup.mc")

(define-list config
  seeds 4242
  start "1700-01-24-15"
  end "1700-12-31"
  clock real
  fps 30
  presented interviewee
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup deception-household-startup
  inhibit classify-wealth
          want-read-mail-driver want-drink-driver idle-go-home-driver sleep-driver want-putter-driver
          feel-charitable-driver want-worship-driver want-attend-guest-driver
          want-eat-out-pub-driver want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver)
