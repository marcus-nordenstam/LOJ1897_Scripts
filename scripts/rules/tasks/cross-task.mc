; ----------------------------------------------------------------------------
; cross ?passage - step up to it, open it if it is shut, and step through into whatever lies
; beyond: a man goes through a door to find out what is on the other side, and seeing the space he
; steps into is how he learns it. The one block that touches a passage: nothing else proposes OPEN
; on one. He stands in the room on his side of it when it begins - getting there is his go-to's -
; so every stance it seeks is in the room he is in. A (sequence ..): every stage tests the world
; in its effects, so a man already at the door, or a door already open, falls through to the next
; stage. While the passage is shut he goes to a stance within reach of it - a crowd at the door
; holds him until one is free. The step through - the one walk the cross proposes itself - ending
; /succ is the cross done, however it ends: its proposer stops wanting it the instant he is
; through. A passage he believes locked, a shut one with no stance by it even past the crowd, an
; OPEN that fails, or a walk he cannot make fails the cross, and the go-to that proposed it tries
; another way.
; ----------------------------------------------------------------------------

(task {@self cross ?passage}:?cross
  (belief-timeout 5 min)
  (tar @excl [k passage] @object)
  (init (check (in-near-room ?passage)))
  (cease (if (substantial (any {@self WALK ? /succ /caused_by ?cross}))
             (then (set-outcome ?cross /succ))))
  (and
    (sequence
      (stage (bind (flip (barred ?passage) (claim (passage-stance ?passage)) @nothing) ?before)
             (effects (if (and (is-spot ?before) (not (stands [k on-spot] ?before)))
                          (then (maintain-proposal {@self go-to ?before [k on-spot]})))))
      (stage (when (or (not (barred ?passage)) (spatial @self can-reach ?passage)))
             (effects (if (barred ?passage)
                          (then (maintain-proposal {@self OPEN ?passage})))))
      (stage (bind (claim (passage-spot-beyond ?passage)) ?beyond)
             (effects (maintain-proposal {@self WALK ?beyond})))
      (stage (effects (set-outcome ?cross /succ))))
    (try (when (and (in-near-room ?passage) (barred ?passage) (not (passage-stance-exists ?passage))))
         (effects (set-outcome ?cross /fail)))
    (try (belief (or (barred-locked ?passage)
                         {@self OPEN ?passage /fail /caused_by ?cross}
                         {@self go-to|WALK ? /fail /caused_by ?cross})
           (effects (set-outcome ?cross /fail))))))
