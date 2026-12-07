; ----------------------------------------------------------------------------
; put ?item ?spot - set the held item down on ?spot, which the proposer chose and claimed.
; Unpresented, he need only be in the spot's space: PUT sets the thing there, and put holds his legs
; so no other act's walk carries him off it first. Presented, he claims
; a stance within reach of the spot - waiting while every stance is taken, failing only when none can
; be stood at - goes to it, faces the spot, reaches the gripping hand to it and opens the hand (UNGRASP).
; ----------------------------------------------------------------------------

(task {@self put ?item ?spot}:?put
  (belief-timeout 5 min)
  (tar @excl [k physical-object] @object)
  (holds legs-motor)
  (and
    (try
      (lod unpresented)
      (role ?space (spatial ?spot space)
        (belief (not (overlaps ?spot (spatial @self space /env)))
          (effects (maintain-proposal {@self enter-room ?space})))))
    (try
      (lod unpresented)
      (role ?space (spatial ?spot space)
        (belief (overlaps ?spot (spatial @self space /env))
          (when (substantial (spatial ?item gripped-by)))
          (effects (maintain-proposal {@self PUT ?item ?spot})))))
    (try
      (lod presented)
      (when (poll (not (stand-spot-in-reach-exists ?spot))))
      (effects (set-outcome ?put /fail)))
    (sequence
      (lod presented)
      (when (substantial (spatial ?item gripped-by)))
      (stage
        (bind (claim (what-stand-spot-in-reach ?spot)) ?stance)
        (effects
          (if (not (stands [k on-spot] ?stance))
              (then (maintain-proposal {@self go-to ?stance [k on-spot]})))))
      (stage
        (bind (spatial ?item gripped-by) ?hand)
        (effects (maintain-proposal {@self TURN-TO ?spot})))
      (stage
        (effects (maintain-proposal {@self REACH-FOR ?spot ?hand})))
      (stage
        (when (spatial @self can-reach ?spot /env))
        (effects (maintain-proposal {@self UNGRASP ?spot ?hand}))))
    (try
      (belief {@self /succ PUT ?item ? /caused_by ?put}
        (effects (set-outcome ?put /succ))))
    (try
      (belief {@self /succ UNGRASP ?spot ? /caused_by ?put}
        (effects (set-outcome ?put /succ))))))
