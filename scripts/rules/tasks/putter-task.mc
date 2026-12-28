; ----------------------------------------------------------------------------
; putter - the monthly home round: one `wander` of home, which walks every known room - and
; a hidden cache in one is noticed, now and then, by perception itself (the sensor's
; notices_hidden_space), as anyone's eye may catch it. Mail is `read-mail` on its own cadence.
; ----------------------------------------------------------------------------

(task {@self putter ?home}:?putter
  (belief-timeout 2 h)
  (tar ^unit)
  (and
    (try
      (effects (maintain-proposal {@self wander ?home})))))
