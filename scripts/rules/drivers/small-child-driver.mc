; ----------------------------------------------------------------------------
; small-child-driver (driver). A child younger than small-child-years stays where he is laid: he does
; nothing for himself, and only what others do brings him anywhere or anyone to him.
; ----------------------------------------------------------------------------


(driver small-child-driver
  (belief {@self age ?years}
    (when (< ?years k-small-child-years))
    (declare-utility unbeatable)
    (effects (maintain-proposal {@self DWELL (spatial @self space) (+ (time hour) 1)}))))
