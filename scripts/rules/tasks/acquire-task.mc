; ----------------------------------------------------------------------------
; acquire ?kind - the act an intent to come to hold an instance of ?kind is to. Its driver
; (acquire-driver) chooses the means and proposes them; it is done when he holds one he owns.
; ----------------------------------------------------------------------------

(task {@self acquire ?kind}:?acquire
  (exclusive-group pursuit)
  (belief-timeout 1 d)
  (tar ?)
  (try
    (role ?held {@self own ?held} (is-a ?held ?kind) (spatial ?held held-by @self)
      (effects (set-outcome ?acquire /succ)))))
