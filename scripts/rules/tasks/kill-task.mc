; ----------------------------------------------------------------------------
; kill ?victim - the act an intent to kill is to. Its driver (kill-driver) chooses the means and
; proposes them; the kill is done when the victim is dead.
; ----------------------------------------------------------------------------

(task {@self kill ?victim}:?kill
  (exclusive-group pursuit)
  (belief-timeout 1 d)
  (tar [k human] @object)
  (flags reportable-crime) (facets blackmailable)
  (try
    (role ?victim {?victim condition [k dead]}
      (effects (set-outcome ?kill /succ)))))
