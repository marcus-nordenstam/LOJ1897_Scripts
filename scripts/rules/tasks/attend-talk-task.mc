; ----------------------------------------------------------------------------
; attend-talk ?talk - ATTENDING: the talk's primary act (ontology/concepts.mon), @self's body with the
; talk ?talk while he has a reason to stay
; (drivers/stay-in-talk-driver.mc), proposed at the keenest of them. Its running requirement keeps him
; within earshot of whom he talks to (in-earshot-of-focus, funcs/preconditions.mc): that man walking
; out of it, @self follows. What takes him out of the talk waits while he is in it, his goodbye to it its
; preparation (tasks/say-goodbye-task.mc). Presented, within the room he
; stands between k-talk-spot-near-m and k-talk-spot-far-m of that man (talk-place-off), on a seat when
; one has a spot free, and on it he sits (SIT); he looks at him (LOOK-AT) and, there, turns his body to
; him (TURN-TO). It never holds his part: he is
; in the talk while he sees the others (thinks/talk-over-think.mc).
; ----------------------------------------------------------------------------

(task {@self attend-talk ?talk}:?attend-talk
  (belief-timeout 2 h)
  (construed-act social-act)
  (tar @excl ^talk)
  (lint-waive try-rungs-not-exclusive)
  (success-cond (not (in-talk @self ?talk)))
  (running-requirements (in-earshot-of-focus ?talk))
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
      (when (substantial ?focus) (poll (not (is-spot (talk-place-off ?talk))) (not (is-facing ?focus))))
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
      (effects (maintain-proposal {@self go-to ?place on-spot})))))
