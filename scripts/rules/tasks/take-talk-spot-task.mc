; ----------------------------------------------------------------------------
; take-talk-spot ?talk - ATTENDING: @self's body with the talk ?talk while he has a reason to stay
; (drivers/stay-in-talk-driver.mc), proposed at the keenest of them. Its running requirement holds him
; in the room of whom he talks to (in-focus-room, funcs/preconditions.mc): that man walking out of it,
; @self follows; an act that would take @self out of it competes with attending, and winning, attending's
; closing says his goodbye to the talk as he goes - his excuse naming that act when it holds him in a
; place away from the room, else his bye. Presented, within the room he
; stands between k-talk-spot-near-m and k-talk-spot-far-m of that man (talk-place-off), on a seat when
; one has a spot free, and on it he sits (SIT); he faces him (LOOK-AT). It never holds his part: he is
; in the talk while he sees the others (thinks/talk-over-think.mc).
; ----------------------------------------------------------------------------

(task {@self take-talk-spot ?talk}:?take-talk-spot
  (belief-timeout 2 h)
  (construed-act social-act)
  (tar @excl [k talk] @object)
  (lint-waive try-rungs-not-exclusive)
  (success-cond (not (in-talk @self ?talk)))
  (running-requirements (in-focus-room ?talk))
  (closing-transition
    (give-up 1 min)
    (sequence
      (stage
        (bind (outbids ?take-talk-spot) ?away)
        (bind (flip (substantial ?away) (act-region ?away) @nothing) ?region)
        (bind (focus-room ?talk) ?room)
        (effects
          (cond
            (case (or (not (in-talk @self ?talk)) (unsubstantial ?away)))
            (case (is-object ?region)
              (if (not (or (= ?region ?room) (within-place ?room ?region)))
                  (then (begin-intent {@self intent {@self SAY (formulaic [] leave-taking excuse (under-way ?away)) ?talk}}
                                      [/utility want 1000]))))
            (else (begin-intent {@self intent {@self SAY (formulaic [] leave-taking bye) ?talk}} [/utility want 1000])))))
      (stage
        (effects (done-closing-transition ?take-talk-spot)))))
  (and
    (try
      (lod presented)
      (lint-waive cacheable-read-in-when)
      (bind (what-focus ?talk) ?focus)
      (when (substantial ?focus))
      (effects (maintain-proposal {@self LOOK-AT ?focus})))
    (try
      (lod presented)
      (lint-waive cacheable-read-in-when)
      (bind (seat-held) ?seat)
      (when (is-object ?seat))
      (effects (maintain-proposal {@self SIT ?seat})))
    (try
      (lod presented)
      (lint-waive cacheable-read-in-when)
      (bind (talk-place-off ?talk) ?place)
      (when (is-spot ?place))
      (effects (maintain-proposal {@self go-to ?place [k on-spot]})))))
