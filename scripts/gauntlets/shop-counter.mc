; shop-counter - a shop with an area behind its counter, where its goods lie:
;   keeper   - stands behind his counter, and sets on it what a customer asks for.
;   customer - buys it from the public side: he never goes behind the counter.

(include "shop-buy.mc")

; The pawn shop has a long counter and a short one.
(define-const k-long-counter-index 1)

; The middle of the floor behind the pawn shop's long counter, along the world's x and z from the
; counter's own.
(define-const k-behind-counter-dx-m 1.3)
(define-const k-behind-counter-dz-m -0.4)

(define-func shop-counter-startup ()
  (shop-startup)
  (shop-front (setup-cast shop)): ?front
  (nth k-long-counter-index (spatial ?front contents counter /env)): ?counter
  (setup-cast counter ?counter)
  (create-entity behind-the-counter (offset-spot (find-spot cleaver /(on-top-of ?counter) /(near ?counter) /env) k-behind-counter-dx-m k-behind-counter-dz-m) ?front): ?behind
  (setup-cast behind ?behind)
  (create-entity cleaver (find-spot cleaver /(on-floor-of ?behind) /env) ?front): ?goods
  (setup-cast goods ?goods)
  (for-each ?pile (spatial ?front contents pile /env)
    (relocate ?pile (find-spot ?pile /(on-top-of ?counter) /env)))
  (setup-cast customer): ?customer
  (setup-cast keeper): ?keeper
  (relocate ?keeper (find-spot ?keeper /(on-floor-of ?front) /env))
  (relocate ?customer (find-spot ?customer /(on-floor-of ?front) /(near ?counter) /(outside ?behind) /env))
  (movement-teach ?keeper ?behind)
  (movement-teach ?keeper ?goods)
  (movement-teach ?customer ?behind)
  (customer-wants ?customer cleaver))

; ?man has gone behind a counter, as he remembers it.
(define-func went-behind-counter (?man)
  (enter-mind ?man)
  (bind ?went @false)
  (for-each ?enter-room (every {@self enter-room ? /ever})
    (if (is-a ?enter-room.target behind-the-counter) (then (bind ?went @true) (break))))
  (exit-mind)
  ?went)

(define-func shop-counter-validate ()
  (setup-cast customer): ?customer
  (setup-cast keeper): ?keeper
  (expect (went-behind-counter ?keeper) "keeper: never went behind his counter")
  (expect (> (acts ?keeper serve-customer succ) 0) "keeper: served nobody")
  (expect (> (acts ?customer buy succ) 0) "customer: never bought the cleaver")
  (expect (not (went-behind-counter ?customer)) "customer: went behind the counter"))

(define-setup shop-counter
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  inhibit errands idle-go-home-driver get-acquainted-driver want-drink-driver want-work
  make shop-counter-startup)
