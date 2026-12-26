; ----------------------------------------------------------------------------
; go-on-acquainting-driver - a man @self has set out to get to know (drivers/get-acquainted-driver.mc) he
; goes on getting to know while the man is still here, still a stranger, and talking with him or open to
; his hail - another man's hail of him he waits out, as his own hail does (sync, tasks/hail-task.mc). Its
; own driver, so that only the minutes he is at it are looked at every think.
; ----------------------------------------------------------------------------

(driver go-on-acquainting-driver
  (belief {@self get-acquainted ?stranger}:?get-acquainted
    (belief (not (knows-name-job-interests ?stranger))
            (not (averse-to ?stranger))
            (acquaint-here ?stranger)
            (or (in-same-talk @self ?stranger) (open-to-hail ?stranger)))
    (declare-utility want (below tell-gossip))
    (effects (maintain-proposal {@self get-acquainted ?stranger} /quit-trying-on-fail
                                /(cost (pursuit-cost ?stranger))))))
