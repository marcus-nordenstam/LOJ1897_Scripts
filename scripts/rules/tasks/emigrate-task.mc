; ----------------------------------------------------------------------------
; emigrate - give up his post (retire), then leave the world (DEPART).
; ----------------------------------------------------------------------------

(task {@self emigrate}:?emigrate
  (belief-timeout 1 d)
  (preemptive-or
    (try
      (belief {@self job ?}
        (effects (maintain-proposal {@self retire}))))
    (try
      (effects (maintain-proposal {@self DEPART})))))
