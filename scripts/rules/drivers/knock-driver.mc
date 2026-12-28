; ----------------------------------------------------------------------------
; knock-driver - what a man does about a locked door of his own home: he knocks, and waits for his
; household to let him in. It keeps him from his bed, so it is worth what his bed is.
; ----------------------------------------------------------------------------

(driver knock-driver
  (role ?door {@self hindered-by ?door locked}
    (role ?home {@self home ?home}
                (door-of-home ?door ?home)
      (role ?housemate {?housemate home ?} (neq ?housemate @self) (lives-in ?housemate ?home)
                       (select (policy first-match))
        (declare-utility (flip {@self alertness sleepy} crisis need) default)
        (effects (maintain-proposal {@self knock ?door ?housemate}))))))
