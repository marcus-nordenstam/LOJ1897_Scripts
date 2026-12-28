; ----------------------------------------------------------------------------
; relapse-driver - a DEPENDENT drinker's drink pressure (the standing {@self craving alcohol}).
; A craving never decays, so he relapses often: a shorter fuse and a higher band than
; want-drink, which excludes him. It raises the same go-drink task.
; ----------------------------------------------------------------------------

(driver relapse-driver
  (cooldown 1 d try-until-succ)
  (belief {@self withdrawal ?withdrawal}
              {@self industriousness ?industriousness}
              {@self devoutness ?devoutness}
              {@self belonging ?belonging}
              {@self age-band youth|young-adult|middle-aged|mature|elderly}
              {@self craving alcohol}
              (unsubstantial (bb-read @self bbk-pub-crowded))
    (bind ?last-drink (initially (last-drink)))
    (belief (out-for-drink ?last-drink))
    (when (>= (days-since ?last-drink) 1))
    ; Withdrawal is a drive, not a trait, so escalating the band on it is legitimate.
    (declare-utility (flip (>= ?withdrawal 0.7) crisis need)
             (* 10.0 (* (min (* (+ 0.5 (* 0.8 ?withdrawal))
                                (+ 0.6 (* 0.6 (- 1.0 ?industriousness)))
                                (- 1.3 (* 0.6 ?devoutness))
                                (- 1.3 (* 0.6 ?belonging))) 1.6)
                        (min (* (days-since-float ?last-drink) 5.0) 45.0))))
    (effects (maintain-proposal {@self go-drink} /(activity (held-role customer))))))
