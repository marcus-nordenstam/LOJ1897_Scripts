; ----------------------------------------------------------------------------
; get ?item - fetch a KNOWN item into hand. The item is CLAIMED - another's claim fails the get -
; and presented he also claims a stance within reach of it, waiting while every stance is taken and
; failing only when none can be stood at. Presented, he goes to the stance and takes the item;
; unpresented, he need only be in its space. Concludes when the take it caused has succeeded.
; ----------------------------------------------------------------------------

(task {@self get ?item}:?get
  (exclusive-group pursuit)
  (belief-timeout 5 min)
  (tar @excl [k physical-object] @object)
  (and
    (try
      (when (not (claim ?item)))
      (effects (set-outcome ?get /fail)))
    (try
      (lod unpresented)
      (role ?space (spatial ?item space)
        (belief (not (within-space @self ?space))
          (effects (maintain-proposal {@self enter-room ?space})))))
    (try
      (lod unpresented)
      (role ?space (spatial ?item space)
        (belief (within-space @self ?space)
          (effects (maintain-proposal {@self take ?item})))))
    (try
      (lod presented)
      (when (poll (not (stand-spot-in-reach-exists ?item))))
      (effects (set-outcome ?get /fail)))
    (sequence
      (lod presented)
      (stage
        (bind (claim (what-stand-spot-in-reach ?item)) ?stance)
        (effects
          (if (not (stands [k on-spot] ?stance))
              (then (maintain-proposal {@self go-to ?stance [k on-spot]})))))
      (stage
        (effects (maintain-proposal {@self take ?item}))))
    (try
      (belief {@self take ?item /succ /caused_by ?get}
        (effects (set-outcome ?get /succ))))))
