; ----------------------------------------------------------------------------
; attend-talk ?talk - ATTENDING: the talk's primary act (ontology/concepts.mon), @self's body with the
; talk ?talk while he has a reason to stay
; (drivers/stay-in-talk-driver.mc), proposed at the keenest of them. Its running requirement keeps him
; in the room of whom he talks to (in-focus-room, funcs/preconditions.mc): that man walking out of it,
; @self follows. When an act outbids it, attending's closing says his goodbye to the talk as he goes -
; his excuse naming the act he goes off to do. Presented, within the room he
; stands between k-talk-spot-near-m and k-talk-spot-far-m of that man (talk-place-off), on a seat when
; one has a spot free, and on it he sits (SIT); he looks at him (LOOK-AT) and, there, turns his body to
; him (TURN-TO). It never holds his part: he is
; in the talk while he sees the others (thinks/talk-over-think.mc).
; ----------------------------------------------------------------------------

(task {@self attend-talk ?talk}:?attend-talk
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
        (bind (outbids ?attend-talk) ?away)
        (effects
          (if (and (in-talk @self ?talk) (substantial ?away) (not (matches ?away {@self say-goodbye ?talk ?})))
              (then
                (bind (under-way ?away) ?reason)
                (maintain-proposal {@self say-goodbye ?talk (formulaic leave-taking excuse ?reason)}
                                   [/activity ?talk])))))
      (stage
        (effects (done-closing-transition ?attend-talk)))))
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
      (bind (what-focus ?talk) ?focus)
      (when (and (substantial ?focus) (not (is-spot (talk-place-off ?talk))) (not (is-facing ?focus))))
      (effects (maintain-proposal {@self TURN-TO ?focus})))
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
