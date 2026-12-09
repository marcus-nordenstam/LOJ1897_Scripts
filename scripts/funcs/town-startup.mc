; The historical town's startup func: the founders, the property seed, the minds' creation
; pass, then the founder generation's pledged marriages and heads. Named by every configs/historical*.mc.


(define-func town-startup ()
  (make-human-founder)
  (seed_property)
  (initialize-minds)
  (seed-founding-matches k-founding-wedding-first-day k-founding-wedding-days)
  (seat-founding-heads)
  (found-households)
  (join-parishes))

; The town on the real clock: the same town, and the first founder cast as the `player` the
; world is presented round (historical_1yr_real.mc's `presented player`).
(define-func town-real-startup ()
  (town-startup)
  (setup-cast player (head (env-entities [k human]))))

(define-const k-founding-wedding-days 5)      ; the window days the founding weddings are spread over

; The founder population: what fraction of the town's residential buildings seat a
; founder at populate, and the adult age band each is minted into.
(define-const k-founder-density 0.2)

(define-func make-human-founder ()
  (for-each ?b (env-entities [k residential-building])
    (for-each ?unit (spatial ?b parts [k unit] /env)
      (if (chance k-founder-density) (make-founder-household ?unit (class-for-residence ?b))))))
