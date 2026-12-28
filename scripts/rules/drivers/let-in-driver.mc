; ----------------------------------------------------------------------------
; let-in-driver - a knock at a door of @self's own home, heard inside it, by one of his household: he
; goes and lets him in.
; ----------------------------------------------------------------------------

(driver let-in-driver
  (role ?home {@self home ?home}
              (spatial @self unit ?home)
    (role ?caller {?caller KNOCK ?door /succ /ever}:?KNOCK (neq ?caller @self)
                  (lives-in ?caller ?home) (door-of-home ?door ?home)
      (when (< (elapsed /minutes ?KNOCK) k-knock-heard-minutes))
      (declare-utility errand)
      (effects (maintain-proposal {@self let-in ?caller ?door} /once)))))
