; ----------------------------------------------------------------------------
; heed-speaker-driver (driver). A man another is speaking to in his talk (another holds its turn)
; stays where he is until the line is said or the speaker lets him go: the speaker does the closing
; in, never the man spoken to, so two men never walk round each other to talk. The decision is made
; by the speaking, so it is unbeatable. Its DWELL is an own act of the talk ([/activity ?talk]), so it
; never competes with his attending the talk.
; ----------------------------------------------------------------------------

(driver heed-speaker-driver
  (belief {@self isa [k human]}
    (bind (what-talk @self) ?talk)
    (when (and (substantial ?talk) (turn-held-by-another ?talk)))
    (declare-utility unbeatable)
    (effects (maintain-proposal {@self DWELL (spatial @self space) (+ (time hour) 1)} [/activity ?talk]))))
