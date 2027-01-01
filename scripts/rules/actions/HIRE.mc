; ----------------------------------------------------------------------------
; HIRE ?worker ?job-id - the officer signs the man standing in front of the book onto
; ONE line of it: the vacant line the officer chose by its job-id, the way RECORD-ADVERT
; and STRIKE-ADVERT name a line. The line carries the job kind, so nothing else rides; a
; man is written by NAME, which he gives when he presents himself. Signing spends whatever
; promise stood against the line. The line being vacant is the proposer's precondition:
; the officer read it off this book, and only he writes it.
; ----------------------------------------------------------------------------

(action {@self HIRE ?worker ?job-id}:?HIRE
  (motor right-hand-motor)
  (track-skill-level personnel)
  (tar ^human)
  (duration (seconds 15 min))
  (effects
    (check (spatial ?worker co-located @self /env))
    (check (substantial (name ?worker)))
    (tolerate (closest employee-register): ?reg)
    (check (substantial ?reg))
    (check (spatial @self can-reach ?reg /env))
    (bind ?hire-written (table-set ?reg (where job-id ?job-id worker @nothing)
                                        worker (name ?worker) level trainee
                                        hiring-date (time date)
                                        offered @nothing offer-date @nothing))
    (check ?hire-written)
    (bind ?line-read (table-match (attr ?reg writing) job-id ?job-id job ?hired-as))
    (check ?line-read)
    (dress-for-work ?worker ?hired-as)
    (set-outcome ?HIRE /succ)))
