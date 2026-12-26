; ----------------------------------------------------------------------------
; take ?item - pick the item up into a free hand (free-hand: the right, else the left). The item
; is CLAIMED, first come first served: a claim another holds fails the take. A free hand is the
; proposer's to ensure, so both hands full fails it too. Presented, he reaches the hand to the
; item and grasps; unpresented, being in its space is enough to grasp it. The outcome try
; concludes once a grasp succeeded /caused-by this task.
;
; THE REACH IS A SELF-ROLE, not a check in the effects: GRASP asserts it, and an act's check
; ABORTS the run, so the rung HOLDS until the item is at hand. It holds his legs while it runs: a
; walk of another act of his would carry him off the reach before the grasp's end, so it waits.
; ----------------------------------------------------------------------------

(task {@self take ?item}:?take
  (belief-timeout 5 min)
  (holds legs-motor)
  (tar @excl ^physical-object)
  (and
    (try
      (belief (not (claimable ?item)))
      (effects (set-outcome ?take /fail)))
    (try
      (belief -{@self GRASP ?item ? /succ /(caused-by ?take)}
        (belief (not (is-object (free-hand))))
        (effects (set-outcome ?take /fail))))
    (try
      (lod presented)
      (belief (spatial @self can-reach ?item /env)
                  -{@self REACH-FOR ?item ? /succ /(caused-by ?take)}
        (claim ?item)
        (belief (is-object (free-hand)))
        (effects (maintain-proposal {@self REACH-FOR ?item (free-hand)}))))
    (try
      (lod presented)
      (belief (spatial @self can-reach ?item /env)
                  {@self REACH-FOR ?item ? /succ /(caused-by ?take)}
        (claim ?item)
        (belief (is-object (free-hand)))
        (effects (maintain-proposal {@self GRASP ?item (free-hand)}))))
    (try
      (lod unpresented)
      (claim ?item)
      (belief (is-object (free-hand)) (overlaps (spatial ?item bounds /env) (spatial @self space /env)))
      (effects (maintain-proposal {@self GRASP ?item (free-hand)})))
    (try
      (belief {@self /succ GRASP ?item ? /(caused-by ?take)}
        (effects (set-outcome ?take /succ))))))
