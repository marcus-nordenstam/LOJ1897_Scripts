; ----------------------------------------------------------------------------
; kill ?victim - the act an intent to kill is to. Its driver (kill-driver) chooses the means and
; proposes them; the kill is done when the victim is dead.
; ----------------------------------------------------------------------------

(task {@self kill ?victim}:?kill
  (belief-timeout 1 d)
  (tar [k human] @object)
  (flags reportable-crime happening blackmailable)
  (try
    (role ?victim {?victim condition [k dead]}
      (effects (set-outcome ?kill /succ)))))
