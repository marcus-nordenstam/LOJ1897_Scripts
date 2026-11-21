; ----------------------------------------------------------------------------
; take ?item - pick the item up into a free hand. The item is CLAIMED, first come first served: a
; claim another holds fails the take and no GRASP is tried.
; With both hands full he first sets the left hand's thing down where he stands; the two hand
; tries propose GRASP with the hand as an ARGUMENT; the outcome try concludes once a grasp
; succeeded /caused_by this task.
;
; THE HAND PREFERENCE IS A CONDITION, not a bid. It was (declare-utility (above LEFT-TAKE)) -
; one act outbidding another - and there is ONE act now, so there is nothing to outbid.
; Said as a condition it is also the truth: the right hand, or the left when the right
; is busy. That makes the two rungs exclusive by construction, so neither can hold
; against the other and re-fight the auction every cycle.
;
; THE REACH IS A SELF-ROLE, not a check in the effects. GRASP asserts co-location, and
; an act's check ABORTS the run rather than deferring it - so the rung must HOLD until
; the item is at hand. It rides a (belief ..) rather than a (when ..) because a
; (spatial ..) read is role-cacheable: on the role it is membership the wake machinery
; maintains, in the gate it is re-evaluated live on every pass.
; ----------------------------------------------------------------------------

(task {@self take ?item}:?take
  (belief-timeout 5 min)
  (tar @excl [k physical-object] @object)
  (and
    (try
      (when (not (claim ?item)))
      (effects (set-outcome ?take /fail)))
    (try
      (when (not (empty (spatial (spatial @self left-hand) grip))))
      (when (not (empty (spatial (spatial @self right-hand) grip))))
      (effects
        (bind @nothing ?held)
        (for-each ?thing (spatial (spatial @self left-hand) grip)
          (bind ?thing ?held)
          (break))
        (maintain-proposal {@self put ?held (spatial @self space)})))
    (try
      (belief (spatial @self can-reach ?item)
        (when (and (claim ?item) (empty (spatial (spatial @self right-hand) grip))))
        (effects (maintain-proposal {@self GRASP ?item (spatial @self right-hand)}))))
    (try
      (belief (spatial @self can-reach ?item)
        (when (and (claim ?item) (empty (spatial (spatial @self left-hand) grip))))
        (when (not (empty (spatial (spatial @self right-hand) grip))))
        (effects (maintain-proposal {@self GRASP ?item (spatial @self left-hand)}))))
    (try
      (belief {@self /succ GRASP ?item ? /caused_by ?take}
        (effects (set-outcome ?take /succ))))))
