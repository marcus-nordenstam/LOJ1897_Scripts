; ----------------------------------------------------------------------------
; heed-speaker-driver (driver). A man another is speaking to in his talk (another holds its turn,
; spoken-to in funcs/talk.mc) stays where he is until the line is said or
; the speaker lets him go: the speaker does the closing in, never the man spoken to, so two men
; never walk round each other to talk. The decision is made by the speaking, so it is unbeatable.
; ----------------------------------------------------------------------------

(driver heed-speaker-driver
  (belief {@self isa [k human]}
    (when (spoken-to))
    (declare-utility unbeatable)
    (effects (maintain-proposal {@self DWELL (spatial @self space) (+ (time hour) 1)}))))

; (spoken-to) - another man holds the turn of the talk @self is in.
(define-func spoken-to ()
  (bind (what-talk @self) ?talk)
  (and (substantial ?talk) (turn-held-by-another ?talk)))
