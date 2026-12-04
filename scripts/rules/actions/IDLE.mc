; ----------------------------------------------------------------------------
; idle (action) - the rest pose of a motor no act runs on.
;
; Nothing proposes this and the engine never runs it: a motor that carries no act IS
; idle, with no act and no belief on it. This declaration exists for its presentation -
; the host plays that pose on every motor that carries nothing - and it is found by the
; (flags idle-action) decoration, never by spelling IDLE in C++.
;
; DWELL is the opposite case and must not carry (flags idle-action) - a stay is PURPOSEFUL,
; part of the task that proposes it. Staying at a post is the work task's own running
; requirement, which is why a man does not wander off to play billiards halfway through his shift.
; ----------------------------------------------------------------------------

(action {@self IDLE ?motor}
  (duration procedural)
  (presentation
    (proc-anim procedural_locomotion)
    (state standing)
    (preroll 0.0) (in inherit) (out inherit))
  (flags idle-action))
