; shop - a shop is a unit on the ground floor of a building of flats, not the building:
;   keeper   - works in the shop, its till already out: he takes its stock, within the unit.
;   customer - stands in the shop: he is a customer of the shift held there.
;   tenant   - lives in a flat over the shop and is at home: he is nobody's customer.
; The shop carries its business's name in its own address, and the flats over it do not.

(define-func shop-startup ()
  (seed-property)
  (head (env-entities shop)): ?shop
  (check (substantial ?shop))
  (setup-cast shop ?shop)
  (shop-front ?shop): ?front
  (create-entity pile ?front): ?till
  (set-attr ?till content-kind coin)
  (set-attr ?till count 0)
  (spatial ?shop building /env): ?building
  (spatial ?building space /env): ?town
  (head (spatial ?building parts residential-unit /env)): ?flat
  (check (substantial ?flat))
  (setup-cast flat ?flat)
  (make-human ?flat lower male): ?tenant
  (setup-cast tenant ?tenant)
  (homes-outside ?building): ?homes
  (nth 0 ?homes): ?keeper-home
  (make-human ?keeper-home middle male): ?keeper
  (setup-cast keeper ?keeper)
  (nth 1 ?homes): ?customer-home
  (make-human ?customer-home middle male): ?customer
  (setup-cast customer ?customer)
  (initialize-minds)
  (gauntlet-employ ?keeper ?shop [n Gauntlet Stores])
  (relocate ?keeper (find-spot ?keeper /(on-floor-of ?front)))
  (relocate ?customer (find-spot ?customer /(on-floor-of ?front) /(near ?till)))
  (movement-teach ?customer ?shop))

; The homes that have rooms to live in, but for those in ?building.
(define-func homes-outside (?building)
  (bind ?homes [])
  (for-each ?home (env-entities residential-unit)
    (if (and (neq (spatial ?home building /env) ?building) (not (empty (spatial ?home rooms /env))))
        (then (bind ?homes (concat ?homes [?home])))))
  ?homes)

; ?man knows he was a customer of a shift held at a place of kind ?kind.
(define-func shop-was-customer (?man ?kind)
  (enter-mind ?man)
  (bind ?found @false)
  (for-each ?part (every {@self take-part ? customer /ever})
    (if (is-a (any /most-substantial {?part.target venue ?}).target ?kind)
        (then (bind ?found @true) (break))))
  (exit-mind)
  ?found)

(define-func shop-validate ()
  (setup-cast shop): ?shop
  (setup-cast flat): ?flat
  (setup-cast keeper): ?keeper
  (setup-cast customer): ?customer
  (setup-cast tenant): ?tenant
  (expect (substantial (address-place-name (attr ?shop address))) "shop: its address carries no business's name")
  (expect (unsubstantial (address-place-name (attr ?flat address))) "flat: its address carries the shop's name")
  (expect (neq (attr ?shop address) (attr ?flat address)) "shop and flat: one address")
  (expect (> (acts ?keeper STOCKTAKE succ) 0) "keeper: never took stock")
  (expect (> (count (spatial (shop-front ?shop) contents pistol /env)) 0) "shop: nothing on its shelves")
  (expect (shop-was-customer ?customer shop) "customer: never a customer of the shop")
  (expect (not (shop-was-customer ?tenant physical-object)) "tenant: a customer at home"))

(define-setup shop
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  inhibit errands idle-go-home-driver get-acquainted-driver want-drink-driver want-work
  make shop-startup)
