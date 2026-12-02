; ----------------------------------------------------------------------------
; take-talk-spot ?talk - where @self stands in the talk ?talk: between k-talk-spot-near-m and
; k-talk-spot-far-m of whom he talks to there (what-focus), box to box (talk-place-off), on a seat when
; one there has a spot free, and on it he sits (SIT). Standing outside that, he walks onto the nearest
; free spot in it, first going into the room that man stands in when he
; does not see him in his own; standing in it, or with no spot in it free, or unpresented, or having taken
; up the hail that brought him in, he keeps where he stands; presented, he faces whom he talks to (LOOK-AT).
; It is the body's part in the talk, proposed by every reason he has to stay with the others
; (drivers/stay-in-talk-driver.mc). It is within the talk and hosts every act within it, so a line's
; purpose there never competes with it, and only what is not of the talk outbids it. Outbid, his body
; goes to what outbid it, and he is still in the talk while he sees the others (thinks/talk-over-think.mc).
; ----------------------------------------------------------------------------


(task {@self take-talk-spot ?talk}:?take-talk-spot
  (belief-timeout 2 h)
  (construed-act social-act)
  (category social (scope ?talk))
  (hosts social reply enter-talk)
  (tar @excl [k talk] @object)
  (lint-waive try-rungs-not-exclusive)
  (success-cond (not (in-talk @self ?talk)))
  (and
    (try
      (lod presented)
      (lint-waive cacheable-read-in-when)
      (bind (what-focus ?talk) ?focus)
      (when (substantial ?focus))
      (effects (maintain-proposal {@self LOOK-AT ?focus})))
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
