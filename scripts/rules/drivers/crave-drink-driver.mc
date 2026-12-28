; ----------------------------------------------------------------------------
; want-drink-driver - the non-dependent's drink pressure; it raises go-drink
; (tasks/go-drink-task.mc). A dependent's pressure is relapse (relapse-driver.mc),
; which raises the same task.
; ----------------------------------------------------------------------------

(driver want-drink-driver
  (cooldown 3 d try-until-succ)
  (belief {@self industriousness ?industriousness}
              {@self withdrawal ?withdrawal}
              {@self age-band youth|young-adult|middle-aged|mature|elderly}
              -{@self craving alcohol}
              (unsubstantial (bb-read @self bbk-pub-crowded))
    (bind ?last-drink (initially (last-drink)))
    (belief (out-for-drink ?last-drink))
    (when (>= (days-since ?last-drink) 3))
    (declare-utility want (* 10.0 (* (min (+ 0.35
                                    (* 0.9 (- 1.0 ?industriousness))
                                    (* 0.8 ?withdrawal)) 1.5)
                             (min (* (days-since-float ?last-drink) 2.0) 30.0))))
    (effects (maintain-proposal {@self go-drink} /(activity (held-role customer))))))
