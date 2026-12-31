; The talkie dialogue suite's setup: the level and the few people its scripts talk to or about, made
; at the start and living nothing before it. talkie brings it up with no .msb, so every man knows only
; what his making gave him and what a script's (@do ..) lines implant - nothing a run lived can move
; an answer. It stands at three on a Sunday afternoon.
; interviewee: the man every script talks to, lower class, English, in a home with a bedroom.
; bedroom: that bedroom. study: a study in another building.
; seen-woman: a woman in a home of her own, whom the interviewee has never seen.
; Nobody reckons his wealth, so the class a man is made with stands, and a script's implanted class
; holds from its first step. No errand takes anyone out of the house, so the interviewee is at home
; and free when the player hails him.

(define-func dialogue-startup ()
  (seed-property)
  (dialogue-room-in-a-home bedroom @nothing): ?bedroom
  (spatial ?bedroom unit /env): ?his-home
  (make-human ?his-home lower male): ?man
  (set-attr ?man name [n Wilbur Parker])
  (set-attr ?man birth-date (create-date 1663 7 11))
  (dialogue-nationality ?man english)
  (setup-cast interviewee ?man)
  (setup-cast bedroom ?bedroom)
  (head (env-entities study)): ?study
  (check (substantial ?study))
  (setup-cast study ?study)
  (dialogue-room-in-a-home bedroom (spatial ?his-home building /env)): ?her-bedroom
  (make-human (spatial ?her-bedroom unit /env) lower female): ?woman
  (set-attr ?woman name [n Zelie Dupre])
  (setup-cast seen-woman ?woman)
  (initialize-minds))

(define-setup dialogue
  label "Dialogue: Wilbur Parker at home on a Sunday afternoon"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make dialogue-startup)
