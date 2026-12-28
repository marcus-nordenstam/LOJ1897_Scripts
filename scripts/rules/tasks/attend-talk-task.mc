; ----------------------------------------------------------------------------
; attend-talk ?talk - ATTENDING: the talk's primary act (ontology/concepts.mon), @self's body with the
; talk ?talk while he has a reason to stay
; (drivers/stay-in-talk-driver.mc), proposed at the keenest of them. Its running requirement keeps him
; within earshot of whom he talks to (in-earshot-of-focus, funcs/preconditions.mc): that man walking
; out of it, @self follows. What takes him out of the talk waits while he is in it, his goodbye to it its
; preparation (tasks/say-goodbye-task.mc). Presented, he goes
; into the room that man stands in and there stands between k-talk-spot-near-m and k-talk-spot-far-m of
; him (talk-place-off), on a seat when one has a spot free, and on it he sits (SIT): he walks to the place
; he picked before he looks for another. He looks at him (LOOK-AT) and, there, turns his body to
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
      (bind ?focus (what-focus ?talk))
      (when (substantial ?focus))
      (effects (maintain-proposal {@self LOOK-AT ?focus})))
    (try
      (lod presented)
      (bind ?focus (what-focus ?talk))
      (when (substantial ?focus))
      (belief (unsubstantial (talk-place-off ?talk)) (not (is-facing ?focus))
              -{@self go-to ? on-spot /(caused-by ?attend-talk)})
      (effects (maintain-proposal {@self TURN-TO ?focus})))
    (try
      (lod presented)
      (bind ?seat (seat-held))
      (when (is-object ?seat))
      (effects (maintain-proposal {@self SIT ?seat})))
    (try
      (lod presented)
      (bind ?place (initially (talk-place-off ?talk)))
      (when (is-spot ?place))
      (belief -{@self go-to ?place on-spot /succ /(caused-by ?attend-talk)}
              -{@self go-to ?place on-spot /fail /(caused-by ?attend-talk)})
      (effects (maintain-proposal {@self go-to ?place on-spot})))
    (try
      (lod presented)
      (bind ?room (talk-place-off ?talk))
      (when (is-object ?room))
      (effects (maintain-proposal {@self enter-room ?room})))))
