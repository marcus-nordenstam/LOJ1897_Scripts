; ----------------------------------------------------------------------------
; seek-loan ?creditor - ask the creditor for a loan and strike it (TAKE-LOAN records the debt): there
; and then when the two are talking, else at the home @self knows for him, called on for it. An
; act a talk allows, it is a part of the talk he asks it in (part-of, funcs/activities.mc): a man
; talking with his friend asks him there, and never leaves him to call at his home for it.
; ----------------------------------------------------------------------------

(task {@self seek-loan ?creditor}:?seek-loan
  (belief-timeout 2 h)
  (tar ^human)
  (and
    (try
      (when (in-same-talk @self ?creditor))
      (effects (maintain-proposal {@self TAKE-LOAN ?creditor})))
    (try
      (role ?cred-home {?creditor home ?cred-home}
                       (not (within-place @self ?cred-home))
                       (go-reachable ?cred-home)
        (when (not (in-same-talk @self ?creditor)))
        (effects (maintain-proposal {@self enter-building ?cred-home}))))
    (try
      (role ?cred-home {?creditor home ?cred-home}
                       (within-place @self ?cred-home)
        (when (not (in-same-talk @self ?creditor)))
        (effects (maintain-proposal {@self TAKE-LOAN ?creditor}))))
    (try
      (belief {@self TAKE-LOAN ?creditor /succ /(caused-by ?seek-loan)}
        (effects (set-outcome ?seek-loan /succ))))
    (try
      (role ?creditor {?creditor condition dead}
        (effects (set-outcome ?seek-loan /fail))))))
