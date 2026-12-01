; ----------------------------------------------------------------------------
; collections - the pile and ware reads, as funcs.
;
; A read needs a body - a local, a walk over candidates, then a value - which is a
; FUNCTION, not a macro: a macro's (do ..) hands back the walk's own result instead of
; the closing expression.
; ----------------------------------------------------------------------------


; (pile-add ?pile ?count): the one write of a pile's count - ?count units onto it, or off it
; when negative. A pile never goes below empty.
(define-func pile-add (?pile ?count)
  (+ (attr ?pile count) ?count): ?total
  (check (>= ?total 0))
  (set-attr ?pile count ?total))

; (coin-pile-in-hand ?who): a coin pile ?who BELIEVES he holds in a hand, or @nothing. His
; carrying-cash-pile is stowed about him, never in a hand.
(define-func coin-pile-in-hand (?who)
  (bind @nothing ?in-hand)
  (for-each ?cand (spatial ?who hold)
    (if (and (is-a ?cand [k pile])
             {?cand content-kind [k coin]}
             (= (spatial ?cand held-by) ?who))
        (then (bind ?cand ?in-hand)
              (break))))
  ?in-hand)

; (held-pile-count ?who ?kind): the loaf-count ?who BELIEVES it carries in the ?kind
; pile (0 if none) - belief-honest (no /env), so it is legal in a (when). Reading
; one's OWN hand is not telepathy; the perceived {pile count N} is it.
(define-func held-pile-count (?who ?kind)
  (bind 0 ?pile)
  (for-each ?cand (spatial ?who hold [k pile])
    (if {?cand content-kind ?kind}
        (then (bind ?cand ?pile))))
  (flip {?pile count ?count} ?count 0))

; (believed-pile-count ?place ?kind): the loaf-count this MIND believes the ?kind pile
; at ?place holds (0 if it believes there is none) - per-mind and no-telepathy. Reads
; the believed contents (never /env) + the perceived {pile count N}.
(define-func believed-pile-count (?place ?kind)
  (bind 0 ?pile)
  (for-each ?cand (spatial ?place contents [k pile])
    (if {?cand content-kind ?kind}
        (then (bind ?cand ?pile))))
  (flip {?pile count ?count} ?count 0))

; (provision-basket ?kitchen): how much food a cook still buys for the larder at ?kitchen - its
; shortfall to the larder target, no more than he can carry, less what he already holds.
(define-func provision-basket (?kitchen)
  (- (min k-carry-cap (- k-larder-target (believed-pile-count ?kitchen [k food])))
     (held-pile-count @self [k food])))

; (believed-home-food-count ?home): the loaf-count this mind believes is in its home
; LARDER (the kitchen pile). The larder lives in the kitchen room, so it resolves the
; believed kitchen first (0 if the mind knows no kitchen).
(define-func believed-home-food-count (?home)
  (flip (spatial ?home room [k kitchen])
        (believed-pile-count (spatial ?home room [k kitchen]) [k food])
        0))

; The kitchen-larder doctrine numbers, in PERSON-DAYS of food (1 prop = 1
; person-day; only a home supper consumes, so a 4-head household eats 4 per
; sim-day). Target 16 = ~4 sim-days; the low-water refill (a basket of 8) puts
; the cook at the counter every OTHER sim-day - pure count-driven cadence.
; larder_target MUST match weapon_seed.h k_home_starter_larder.
(define-const k-larder-target 16)

; One basket: what the cook carries home in one trip. MUST stay under the
; hand's grip capacity (single-valued once bag-as-stack lands).
(define-const k-carry-cap 8)
