; PLAY-GAME - a game at a pub, proposed by the gamble task (tasks/gamble-task.mc). Each game played
; deepens his gambling-addiction, the disposition gamble-urge-driver reads, and its /succ memory is
; the last game days-since-last reads.

(action {@self PLAY-GAME}:?PLAY-GAME
  (construed-act play-act)
  (motor body-motor)
  (track-skill-level [k gaming])
  (duration (seconds 90 min))
  (flags kind-fold)          
  (effects
    (set-attr @self gambling-addiction
              (min 1.0 (+ (attr @self gambling-addiction) 0.5)))
    (set-outcome ?PLAY-GAME /succ)))
