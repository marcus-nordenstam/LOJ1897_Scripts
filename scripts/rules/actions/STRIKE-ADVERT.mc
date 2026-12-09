; ----------------------------------------------------------------------------
; strike-advert ?reg ?job-id - the twin of RECORD-ADVERT: the notice has come down, so the
; line's `advertise-date` is cleared.
; ----------------------------------------------------------------------------

(action {@self STRIKE-ADVERT ?reg ?job-id}:?STRIKE-ADVERT
  (motor right-hand-motor)
  (track-skill-level [k personnel])
  (tar [k document] @object)
  (duration (seconds 5 min))
  (effects
    (check (spatial @self can-reach ?reg /env))
    (bind (table-set ?reg (where job-id ?job-id) advertise-date @nothing) ?strike-written)
    (check ?strike-written)
    (set-outcome ?STRIKE-ADVERT /succ)))
