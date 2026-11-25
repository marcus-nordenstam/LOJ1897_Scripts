; ----------------------------------------------------------------------------
; get-job - the act an intent to get a job is to. Its driver (job-search-driver) reads the board
; and applies, and taking up an offer performs it; it is done when he holds a job.
; ----------------------------------------------------------------------------

(task {@self get-job}:?get-job
  (belief-timeout 1 d)
  (try
    (belief {@self job ?}
      (effects (set-outcome ?get-job /succ)))))
