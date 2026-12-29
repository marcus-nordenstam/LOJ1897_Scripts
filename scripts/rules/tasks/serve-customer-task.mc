; ----------------------------------------------------------------------------
; serve-customer ?customer ?kind - the keeper of a shop, behind his counter, fetches goods of ?kind he
; keeps there and sets them on the counter before ?customer, who pays into the till and takes them
; (tasks/buy-task.mc). Observable: a shop is served in the open.
; ----------------------------------------------------------------------------

(task {@self serve-customer ?customer ?kind}:?serve-customer
  (belief-timeout 10 min)
  (construed-act toil-act)
  (obs)
  (tar ^human)
  (aux ?)
  (role ?behind ^behind-the-counter (spatial ?behind space (spatial @self space))
    (sequence
      (stage
        (effects
          (if (not (within-space @self ?behind))
              (then (maintain-proposal {@self enter-room ?behind})))))
      (stage
        (role ?goods (spatial ?behind contents) (is-a ?goods ?kind) (claimable ?goods)
                     (select (policy first-match)))
        (effects
          (if (empty (spatial @self hold ?kind))
              (then (maintain-proposal {@self get ?goods})))))
      (stage
        (bind ?held (head (spatial @self hold ?kind)))
        (bind ?spot (claim (spot-before-customer ?held ?customer) ?held))
        (effects (maintain-proposal {@self put ?held ?spot})))
      (stage
        (effects (set-outcome ?serve-customer /succ))))))

; Goods of ?kind lie in the area ?behind, or @self has fetched one.
(define-func goods-to-serve (?kind ?behind)
  (or (not (empty (spatial ?behind contents ?kind))) (not (empty (spatial @self hold ?kind)))))

; The free spot nearest ?customer on a counter of the room, for ?item; @fail when none has room.
(define-func spot-before-customer (?item ?customer)
  (bind ?best @fail)
  (for-each ?counter (spatial (spatial @self space) contents counter)
    (find-spot ?item /(on-top-of ?counter) /(near ?customer)): ?spot
    (if (and (is-spot ?spot)
             (or (not (is-spot ?best)) (< (distance ?spot ?customer) (distance ?best ?customer))))
        (then (bind ?best ?spot))))
  ?best)
