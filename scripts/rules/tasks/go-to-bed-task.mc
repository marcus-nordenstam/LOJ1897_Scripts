; ----------------------------------------------------------------------------
; go-to-bed ?home - SLEEP in a bedroom of ?home. It requires that he stands inside ?home for as long
; as it runs, which enter-building achieves before go-to-bed is proposed and again if he is taken out. Inside, getting to a bedroom is enter-room-kind's,
; and he sleeps once it has brought him in; a home the search finds no bedroom in is slept in
; wherever he stands in it. He is done when he has slept.
; ----------------------------------------------------------------------------

(define-func go-to-bed-in-bedroom (?home)
  (tolerate (spatial @self space)): ?here
  (cond (case (unsubstantial ?here) @false)
        (else (and (is-a ?here bedroom)
                   (spatial ?here unit ?home)))))

(task {@self go-to-bed ?home}:?go-to-bed
  (try-again-after 30 min)
  (belief-timeout 30 min)
  (tar @excl ^unit)
  (running-requirements (inside ?home))
  (preemptive-or
    (try (belief {@self SLEEP /succ /(caused-by ?go-to-bed)})
         (effects (set-outcome ?go-to-bed /succ)))
    (try (belief (or (and (go-to-bed-in-bedroom ?home)
                              (unsubstantial (any {@self enter-room-kind ? ? /(caused-by ?go-to-bed)})))
                         (substantial (any {@self enter-room-kind|find-room ? ? /fail /(caused-by ?go-to-bed)})))
           (effects (maintain-proposal {@self SLEEP}))))
    (try (effects (maintain-proposal {@self enter-room-kind bedroom ?home} /tolerate-fail)))))
