; ----------------------------------------------------------------------------
; plan-occasion ?kind ?date - the host STAGES an occasion held on ?date and has an
; invitation carried to every friend whose home he can place.
;
; Staging is MENTAL: an occasion is a Mental Object (concepts.mon `occasion`), never an
; env entity - it has no body, no archetype and no place in the world. What it has is a
; host, a venue, hours and a date, and those beliefs ARE the gathering. The invitations
; are the opposite: paper, physical, so each one is a sub-task that mints it through the
; CREATE-ENTITY action rather than from here.
;
; The occasion is stashed on the running task under `occasion`, so a restarted round
; re-reads it instead of inventing a second gathering for the same evening.
;
; Staging is all this task does, and it concludes the moment it is done. INVITING is
; not part of it: it is a standing condition (I host an occasion, this friend has
; no invitation yet) that raises one invite-guest per guest, so it lives in a driver -
; a sibling rung here would die with the task the instant the staging concluded.
; ----------------------------------------------------------------------------



(task {@self plan-occasion ?kind ?date}:?plan-occasion
  (exclusive-group pursuit)
  (belief-timeout 1 h)
  (flags preparatory)
  (sequence
    (role ?my-home {@self home ?my-home}

      ; The occasion itself - invented once, then read back from the blackboard.
      (stage
        (effects
          (if (bb-any ?plan-occasion bbk-occasion)
              (then (bind (bb-read ?plan-occasion bbk-occasion) ?occ))
              (else
                (o /invent ?kind): ?occ
                (bb-write ?plan-occasion bbk-occasion ?occ)))))

      ; Its constitutive facts, each gated on what is already there, so a restarted stage adds
      ; nothing twice.
      (stage
        (effects
          (if (none {?occ host ?})         (then (begin-belief {?occ host @self})))
          (if (none {?occ venue ?})        (then (begin-belief {?occ venue ?my-home})))
          (if (none {?occ held-on ?})      (then (begin-belief {?occ held-on (occasion-held-on ?date k-occasion-start-hour k-occasion-end-hour)})))))

      (stage
        (effects
          (bb-clear ?plan-occasion bbk-occasion)
          (set-outcome ?plan-occasion /succ))))))
