; ----------------------------------------------------------------------------
; take ?item - pick the item up into a free hand (free-hand: the right, else the left). The item
; is CLAIMED, first come first served: a claim another holds fails the take. A free hand is the
; proposer's to ensure, so both hands full fails it too. Presented, he reaches the hand to the
; item and grasps; unpresented, being in its space is enough to grasp it. The outcome try
; concludes once a grasp succeeded /caused_by this task.
;
; THE REACH IS A SELF-ROLE, not a check in the effects: GRASP asserts it, and an act's check
; ABORTS the run, so the rung HOLDS until the item is at hand - and until his legs carry him
; nowhere: a reach read off the world while he walks past is gone by the grasp's end.
; ----------------------------------------------------------------------------

(task {@self take ?item}:?take
  (belief-timeout 5 min)
  (tar @excl [k physical-object] @object)
  (and
    (try
      (when (not (claim ?item)))
      (effects (set-outcome ?take /fail)))
    (try
      (belief -{@self GRASP ?item ? /succ /caused_by ?take}
        (when (not (is-object (free-hand))))
        (effects (set-outcome ?take /fail))))
    (try
      (lod presented)
      (belief (spatial @self can-reach ?item /env)
                  -{@self WALK ?}
                  -{@self REACH-FOR ?item ? /succ /caused_by ?take}
        (when (and (claim ?item) (is-object (free-hand))))
        (effects (maintain-proposal {@self REACH-FOR ?item (free-hand)}))))
    (try
      (lod presented)
      (belief (spatial @self can-reach ?item /env)
                  -{@self WALK ?}
                  {@self REACH-FOR ?item ? /succ /caused_by ?take}
        (when (and (claim ?item) (is-object (free-hand))))
        (effects (maintain-proposal {@self GRASP ?item (free-hand)}))))
    (try
      (lod unpresented)
      (when (and (claim ?item) (is-object (free-hand)) (overlaps (spatial ?item bounds /env) (spatial @self space /env))))
      (effects (maintain-proposal {@self GRASP ?item (free-hand)})))
    (try
      (belief {@self /succ GRASP ?item ? /caused_by ?take}
        (effects (set-outcome ?take /succ))))))
