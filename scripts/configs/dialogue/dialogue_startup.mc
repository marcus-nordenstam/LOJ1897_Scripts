; The bring-up of the dialogue test world (dialogue_world.mc).

(include "../gauntlets/gauntlet-helpers.mc")

(define-func dialogue-startup ()
  (seed_property)
  (dialogue-room-in-a-home [k bedroom] @nothing): ?bedroom
  (spatial ?bedroom unit /env): ?his-home
  (make-human ?his-home [k lower] [k male]): ?man
  (set-attr ?man name [n Wilbur Parker])
  (set-attr ?man birth-date (create-date 1663 7 11))
  (dialogue-nationality ?man [k english])
  (setup-cast interviewee ?man)
  (setup-cast bedroom ?bedroom)
  (head (env-entities [k study])): ?study
  (check (substantial ?study))
  (setup-cast study ?study)
  (dialogue-room-in-a-home [k bedroom] (spatial ?his-home building /env)): ?her-bedroom
  (make-human (spatial ?her-bedroom unit /env) [k lower] [k female]): ?woman
  (set-attr ?woman name [n Zelie Dupre])
  (setup-cast seen-woman ?woman)
  (initialize-minds))
