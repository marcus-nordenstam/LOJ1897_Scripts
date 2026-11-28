; ----------------------------------------------------------------------------
; collect-applications ?wp - the recruiting officer's OFFICE post: fetch the job
; applications that have arrived in ?wp's incoming mail-stack. Its precondition is that @self knows
; where that stack is (knows-thing-in), which find-thing achieves; the sequence walks to it and
; lifts the applications via take-applications. Concluded once the stack is
; swept this round. This is the work-side twin of read-mail (the HOME post): the home
; task keeps letters addressed to ME, this one keeps every application, whoever it names.
; ----------------------------------------------------------------------------

(task {@self collect-applications ?wp}:?collect-applications
  (belief-timeout 2 h)
  (preconditions (knows-thing-in [k mail-stack] ?wp))
  (aspect labour)
  ; OBSERVABLE: the office round is done in the open, so anyone in the room reads it off
  ; him - which is how an applicant tells WHO the recruiting officer is, the way you tell
  ; the bartender by the bartending. The param is the WORKPLACE, a real place - a building, a
  ; unit or a room: a task can only be published to onlookers if its fields externalize, and an
  ; ORG cannot.
  (obs)
  (tar @excl [k structure|space] @object)
  (sequence

    (stage
      (role ?stk [k mail-stack] (within-space ?stk ?wp))
      (effects
        (if (not (stands [k reach] ?stk))
            (then (maintain-proposal {@self go-to ?stk [k reach]})))))

    (stage
      (effects (maintain-proposal {@self take-applications ?stk})))

    (stage
      (effects (set-outcome ?collect-applications /succ)))))
