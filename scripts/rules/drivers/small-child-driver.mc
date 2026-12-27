; ----------------------------------------------------------------------------
; small-child-driver (driver). A child younger than small-child-years stays where he is laid and sleeps
; there when he is tired: he does nothing else for himself, and only what others do brings him anywhere
; or anyone to him.
; ----------------------------------------------------------------------------


(driver small-child-driver
  (belief {@self age ?years}
    (when (< ?years k-small-child-years))
    (declare-utility unbeatable)
    (preemptive-or
      (try
        (belief {@self alertness tired|sleepy} {@self pain ?pain}
          (when (< ?pain k-rousing-pain))
          (effects (maintain-proposal {@self SLEEP}))))
      (try
        (effects (maintain-proposal {@self DWELL (spatial @self space) (+ (time hour) 1)}))))))
