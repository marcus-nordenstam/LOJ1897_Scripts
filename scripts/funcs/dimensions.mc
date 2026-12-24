; What a band is worth as virtue, on every banded dimension.
(define-table band-virtue-table (fields band virtue)
  (record good      0.85)
  (record fair      0.65)
  (record lax       0.25)
  (record devout    0.85)
  (record observant 0.65)
  (record secular   0.25))

; The virtue of the band ?who holds on ?dim, ?unknown when he holds none.
(define-func band-virtue (?who ?dim ?unknown)
  (any /most-substantial {?who ?dim ?band=@nothing})
  (bind ?unknown ?virtue)
  (for-each-row band-virtue-table /(band ?held) /(virtue ?worth)
    (if (= ?band ?held) (then (bind ?worth ?virtue) (break))))
  ?virtue)

; repute-fold - the seven-term mean the repute band-cut reads, for @self or ?other.
(define-func repute-fold (?who)
  (any /most-substantial {?who decorum ?decorum=k-unknown-band-virtue})
  (bind (count (every <ever-lover ?who ?>:@o)) ?liaisons)
  (/ (+ (band-virtue ?who honesty k-unknown-band-virtue)
        (band-virtue ?who diligence k-unknown-band-virtue)
        (band-virtue ?who generosity k-unknown-band-virtue)
        (band-virtue ?who sobriety k-unknown-band-virtue)
        (band-virtue ?who piety k-unknown-band-virtue)
        ?decorum
        (- 0.85 (* (>= ?liaisons 1) 0.30)
                (* (>= ?liaisons 2) 0.30))) 7.0))

; An unknown band reads fair: the benefit of the doubt.
(define-const k-unknown-band-virtue 0.65)
