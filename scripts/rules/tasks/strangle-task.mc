; ----------------------------------------------------------------------------
; strangle ?victim - a killing means pursue-kill (drivers/kill-driver.mc) proposes to a
; strong hand: reach the victim, then STRANGLE until he is dead. The blows are the (obs)
; witnessed violent acts that carry the blame. Concludes on the victim's death, this hand's
; or another's.
; ----------------------------------------------------------------------------


(task {@self strangle ?victim}:?strangle
  (exclusive-group pursuit)
  (belief-timeout 10 min)
  (track-skill-level [k garrotting])
  (tar [k human] @object)
  (construed-act harm-act) (theme violent-to) (contradicts life)
  (flags reportable-crime) (facets blackmailable)
  (and
    ; REACH: route to the victim's known location, else their home.
    (try
      (when (and (not (near-enough [k reach] ?victim))
                 -{?victim condition [k dead]}
                 (spatial ?victim space)))
      (effects (maintain-proposal {@self go-to ?victim [k reach]})))
    (try
      (role ?vhome {?victim home ?vhome}
                   -{?victim condition [k dead]}
        (when (and (not (near-enough [k reach] ?victim))
                   (unknown (spatial ?victim space))))
        (effects (maintain-proposal {@self enter-building ?vhome}))))

    ; THE BLOW: a living victim within reach - CHOKE the life out of them.
    (try
      (when (and (near-enough [k reach] ?victim)
                 -{?victim condition [k dead]}))
      (declare-utility always-pick)
      (effects (maintain-proposal {@self STRANGLE ?victim})))

    ; CONCLUDE: the victim is dead - the method is spent.
    (try
      (role ?victim {?victim condition [k dead]}
        (effects (set-outcome ?strangle /succ))))))
