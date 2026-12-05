; ----------------------------------------------------------------------------
; seek-loan ?creditor - ask the creditor for a loan and strike it (TAKE-LOAN records the debt): there
; and then when the two are talking, else at the home @self knows for him, called on for it. A
; conversation act, it is a part of the talk he asks it in (part-of, funcs/activities.mc): a man
; talking with his friend asks him there, and never leaves him to call at his home for it.
; ----------------------------------------------------------------------------

(task {@self seek-loan ?creditor}:?seek-loan
  (belief-timeout 2 h)
  (under conversation)
  (tar [k human] @object)
  (and
    (try
      (when (in-same-talk @self ?creditor))
      (effects (maintain-proposal {@self TAKE-LOAN ?creditor})))
    (try
      (role ?cred_home {?creditor home ?cred_home}
                       (not (within-place @self ?cred_home))
                       (go-reachable ?cred_home)
        (when (not (in-same-talk @self ?creditor)))
        (effects (maintain-proposal {@self enter-building ?cred_home}))))
    (try
      (role ?cred_home {?creditor home ?cred_home}
                       (within-place @self ?cred_home)
        (when (not (in-same-talk @self ?creditor)))
        (effects (maintain-proposal {@self TAKE-LOAN ?creditor}))))
    (try
      (belief {@self TAKE-LOAN ?creditor /succ /caused_by ?seek-loan}
        (effects (set-outcome ?seek-loan /succ))))
    (try
      (role ?creditor {?creditor condition [k dead]}
        (effects (set-outcome ?seek-loan /fail))))))
