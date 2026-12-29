; ----------------------------------------------------------------------------
; look-free (think) - a man @self holds busy looks free of it to him for now: in sight away from where he
; said the busy line, at a dwell he began since, or watched at nothing (thinks/look-idle-think.mc) for
; k-look-idle-seconds, until he is about something again or out of sight. A man idle where he was busy, or at a
; dwell he was at when he said it, is still about it: the barman standing behind his bar. Seeing the act he
; named come to an end frees nobody: he may be on to the next.
; ----------------------------------------------------------------------------

(think look-free
  (role ?man {?man busy ?}:?busy
    (preemptive-or
      (try
        (belief (in-sight ?man)
                (not (same-place (spatial ?man space) (place-of ?busy.target)))
                {?man DWELL ? ? /pres}:?DWELL
                (not (happened-since ?busy ?DWELL)))
        (effects (maintain-belief {?man look-free ?busy.target})))
      (try
        (belief {?man look-idle ?busy.target}:?look-idle)
        (when (>= (elapsed /seconds ?look-idle) k-look-idle-seconds))
        (effects (maintain-belief {?man look-free ?busy.target}))))))
