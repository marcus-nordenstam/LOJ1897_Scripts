; The historical town's startup func: the founders, the property seed, the minds' creation
; pass, then the founder generation's pledged marriages and heads. Named by every configs/historical*.mc.


(define-func town-startup ()
  (make-human-founder)
  (seed-property)
  (initialize-minds)
  (seed-founding-matches k-founding-wedding-first-day k-founding-wedding-days)
  (seat-founding-heads)
  (found-households)
  (join-parishes))

; The town on the real clock: the same town, and the first founder cast as the `player` the
; world is presented round (historical_1yr_real.mc's `presented player`).
(define-func town-real-startup ()
  (town-startup)
  (setup-cast player (head (env-entities human))))

(define-const k-founding-wedding-days 5)      ; the window days the founding weddings are spread over

; The founder population: what fraction of the town's homes, whatever building holds them, seat a
; founder at populate, and the adult age band each is minted into.
(define-const k-founder-density 0.2)

(define-func make-human-founder ()
  (for-each ?home (env-entities residential-unit)
    (if (chance k-founder-density)
      (then (make-founder-household ?home (class-for-residence (spatial ?home building /env)))))))
