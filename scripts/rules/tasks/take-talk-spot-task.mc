; ----------------------------------------------------------------------------
; take-talk-spot ?talk - where @self stands in the talk ?talk: between (k-talk-spot-near-m) and
; (k-talk-spot-far-m) of whom he talks to there (what-focus), box to box (talk-place-off), on a seat when
; one there has a spot free, and on it he sits (SIT). Standing outside that, he walks onto the nearest
; free spot in it, first going into the room that man stands in when he
; does not see him in his own; standing in it, or with no spot in it free, or unpresented, or having taken
; up the hail that brought him in, he keeps where he stands. It holds his legs whatever it does, so what would walk him off outbids his part in the talk
; and its closing is said first. Proposed by his part (tasks/maintain-talk-presence-task.mc), which faces
; him whom he talks to (LOOK-AT).
; ----------------------------------------------------------------------------

(include "../../macros/tunables.mc")

(task {@self take-talk-spot ?talk}:?take-talk-spot
  (belief-timeout 2 h)
  (construed-act social-act)
  (tar @excl [k talk] @object)
  (success-cond (not (in-talk @self ?talk)))
  (and
    (try
      (lod unpresented)
      (effects (maintain-proposal {@self DWELL (spatial @self space) (+ (time hour) 1)})))
    (try
      (lod presented)
      (lint-waive cacheable-read-in-when)
      (bind (talk-place-off ?talk) ?place)
      (when (not (or (is-spot ?place) (is-object ?place))) (unsubstantial (seat-held)))
      (effects (maintain-proposal {@self DWELL (spatial @self space) (+ (time hour) 1)})))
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
      (effects (maintain-proposal {@self go-to ?place [k on-spot]})))
    (try
      (lod presented)
      (lint-waive cacheable-read-in-when)
      (bind (talk-place-off ?talk) ?place)
      (when (is-object ?place))
      (effects (maintain-proposal {@self enter-room ?place})))))
