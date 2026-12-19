; ----------------------------------------------------------------------------
; gamble ?venue - go to the pub and play there (PLAY-GAME).
; ----------------------------------------------------------------------------

(task {@self gamble ?venue}:?gamble
  (belief-timeout 3 h)
  (tar ^pub-building)
  (and
    (try
      (belief (not (spatial @self building ?venue))
        (effects (maintain-proposal {@self enter-building ?venue}))))
    (try
      (belief (spatial @self building ?venue)
        (effects (maintain-proposal {@self PLAY-GAME}))))
    (try
      (belief {@self PLAY-GAME /succ /(caused-by ?gamble)}
        (effects (set-outcome ?gamble /succ))))))
