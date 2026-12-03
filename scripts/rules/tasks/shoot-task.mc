; ----------------------------------------------------------------------------
; shoot ?victim - a killing means pursue-kill (drivers/kill-driver.mc) proposes to a man
; holding a firearm: reach the victim (where he is, else his home) and SHOOT until he is dead.
; The blows (SHOOT) are the (obs) witnessed acts that carry the blame.
; ----------------------------------------------------------------------------


(task {@self shoot ?victim}:?shoot
  (exclusive-group pursuit)
  (belief-timeout 5 min)
  (track-skill-level [k marksmanship])
  (tar [k human] @object)
  (construed-act harm-act) (theme violent-to) (contradicts life)
  (flags reportable-crime) (facets blackmailable)
  (init (check (not (empty (spatial @self hold [k firearm])))))
  (and
    ; REACH (armed only): route to the victim's known location, else their home.
    (try
      (when (and (not (near-enough [k reach] ?victim))
                 (not (empty (spatial @self hold [k firearm])))
                 -{?victim condition [k dead]}
                 (spatial ?victim space)))
      (effects (maintain-proposal {@self go-to ?victim [k reach]})))
    (try
      (role ?vhome {?victim home ?vhome}
                   -{?victim condition [k dead]}
        (when (and (not (near-enough [k reach] ?victim))
                   (not (empty (spatial @self hold [k firearm])))
                   (unknown (spatial ?victim space))))
        (effects (maintain-proposal {@self enter-building ?vhome}))))

    ; THE SHOT: armed, a living victim within reach - fire.
    (try
      (when (and (near-enough [k reach] ?victim)
                 (not (empty (spatial @self hold [k firearm])))
                 -{?victim condition [k dead]}))
      (declare-utility always-pick)
      (effects (maintain-proposal {@self SHOOT ?victim})))

    ; CONCLUDE: the victim is dead - the method is spent.
    (try
      (role ?victim {?victim condition [k dead]}
        (effects (set-outcome ?shoot /succ))))))
