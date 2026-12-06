; ----------------------------------------------------------------------------
; PUT ?item ?spot - the unpresented shortcut: the thing is now on ?spot, a spot the proposer
; chose and claimed. No stance, no reach: he need only be in the spot's space.
;
; THE HAND IS DERIVED, only so its grip can be cleared, which is why this act is not
; sided and sits on the body motor.
; ----------------------------------------------------------------------------

(action {@self PUT ?item ?spot}:?PUT
  (lod unpresented)
  (motor body-motor)
  (tar @excl)
  (duration (seconds 1 min))

  (init
    (check (substantial (spatial ?item gripped-by /env))))

  (effects
    ; You must be where the thing is going: the shortcut skips the reach, not the journey.
    (check (overlaps ?spot (spatial @self space /env)))
    (release-grip ?item ?spot)
    (set-outcome ?PUT /succ)))
