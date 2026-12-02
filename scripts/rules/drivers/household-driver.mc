; ----------------------------------------------------------------------------
; The home-leisure drivers: a bored bookish man reads in his study (read-at), a crowded man
; withdraws there or rests, and a strained man rests at home (rest). The study gate reads his
; OWN spatial index of the home, (spatial ?home room [k study]).
; ----------------------------------------------------------------------------


(define-const k-read-intellect-threshold 0.5)

(driver household-read-driver
  (belief {@self stimulation [k bored|restless]}
              {@self intellect ?intellect}
              {@self home ?home}
              (spatial ?home room [k study])
    (declare-utility want)
    (preemptive-or
      (try
        (belief {@self interest [k academic-field|literature]}
          (effects (maintain-proposal {@self read-at ?home} /quit-trying-on-fail))))
      (try
        (when (>= ?intellect k-read-intellect-threshold))
        (effects (maintain-proposal {@self read-at ?home} /quit-trying-on-fail))))))

(driver household-retreat-driver
  (belief {@self company [k crowded]}
              {@self home ?home}
    (declare-utility want)
    (preemptive-or
      (try
        (belief (spatial ?home room [k study])
          (effects (maintain-proposal {@self read-at ?home} /quit-trying-on-fail))))
      (try
        (effects (maintain-proposal {@self rest ?home} /quit-trying-on-fail))))))

(driver household-rest-driver
  (belief {@self ease [k strained|frayed]}
              {@self home ?home}
    (declare-utility want (flip {@self ease [k frayed]} k-frayed-rest-value k-strained-rest-value))
    (effects (maintain-proposal {@self rest ?home} /quit-trying-on-fail))))

; ----------------------------------------------------------------------------
; set-mealtimes-driver - the one who cooks for the household fixes its meal hours while he does
; not know when the home's supper is held: he proposes the set-mealtimes task
; (tasks/set-mealtimes-task.mc), which says the hours aloud to the household and then holds them
; himself. A member who does not know them asks the cook (thinks/wonder-mealtimes-think.mc).
; ----------------------------------------------------------------------------


(driver set-mealtimes-driver
  (cooldown 1 m try-until-succ)

  (role ?household [k household] {?household cook @self}
    (role ?home {@self home ?home}
      (role -?supper [k supper] {?supper venue ?home} {?supper held-on ?})
      (declare-utility want)
      (effects (maintain-proposal {@self set-mealtimes ?household})))))

; (Provisioning is the pressure-driven cook errand in drivers/provisioning-driver.mc - the
; kitchen larder count IS the schedule.)

; What resting bids within the want band, strained and frayed.
(define-const k-strained-rest-value 250.0)

(define-const k-frayed-rest-value 450.0)
