; ----------------------------------------------------------------------------
; read-job-board ?board - go to the parish church that keeps the job board and read every
; notice posted there that @self has not read (read-doc); reading a notice is how he learns
; of the vacancy it names. Preparation for getting a job (drivers/job-search-driver.mc).
; ----------------------------------------------------------------------------

(task {@self read-job-board ?board}:?read-job-board
  (exclusive-group pursuit)
  (belief-timeout 30 min)
  (aspect labour)
  (flags preparatory)
  (tar [k church-building] @object)
  (stable-or
    (try
      (lock)
      (role ?ad [k job-posting] (spatial ?ad building ?board)
                                -{@self READ ?ad /succ}
                                (select (score (near @self ?ad)) (policy first-match))
        (effects (maintain-proposal {@self read-doc ?ad}))))
    (try
      (when (not (spatial @self building ?board)))
      (effects (maintain-proposal {@self enter-building ?board})))
    (try
      (role -?posting [k job-posting] (spatial ?posting building ?board) -{@self READ ?posting /succ})
      (effects (set-outcome ?read-job-board /succ)))))
