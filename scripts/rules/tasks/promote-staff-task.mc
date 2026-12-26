; ----------------------------------------------------------------------------
; promote-staff ?worker - the DOING of a boss advancing a subordinate: go to the
; workplace and TELL him his new job level (the boss tells it, the worker hears and
; adopts it - no cross-mind write). The next rung is read off the worker's current rank
; the boss knows from reading the roster (read-roster); the level-rank ladder steps it.
; The decision (employment_think promotion) proposes this task and owns its life.
; ----------------------------------------------------------------------------

(task {@self promote-staff ?worker}:?promote-staff
  (belief-timeout 30 min)
  (track-skill-level personnel)
  (tar ^human)
  (and
    ; GO: not at the workplace -> travel to it.
    (try
      (role ?job {@self job ?job}
        (role ?org {?job org ?org}
          (role ?wp {?org workplace ?wp}
            (belief (not (within-space @self ?wp)))
            (effects (maintain-proposal {@self enter-room ?wp}))))))

    ; TELL: at the workplace -> tell him his next rung; he hears and adopts {?worker job.level ?next}.
    (try
      (role ?job {@self job ?job}
        (role ?org {?job org ?org}
          (role ?wp {?org workplace ?wp}
            (belief (within-space @self ?wp))
            (effects
              (any /most-substantial {?worker job.level ?cur})
              (table-match level-rank level ?cur rank ?rank)
              (table-match level-rank rank (+ ?rank 1) level ?next)
              (maintain-intent {@self intent {@self SAY (msg /utterable {?worker job.level ?next}) ?worker}}))))))))
