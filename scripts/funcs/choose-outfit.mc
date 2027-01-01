; ----------------------------------------------------------------------------
; choose-outfit - what a person wears, picked for him by his sex, his class and his trade (tables/outfits.mc).
; The articles are things of the world, his own; what he changes out of he keeps about him, out of sight.
; ----------------------------------------------------------------------------

(include "make-person.mc")

(define-func (one-outfit-of ?outfits)
  (rng-stream chosen-outfits)
  (flip (substantial ?outfits) (nth (random-int 0 (- (count ?outfits) 1)) ?outfits) @nothing))

; The outfit of one of ?gender and ?class.
(define-func (choose-outfit ?gender ?class)
  (bind ?suiting @nothing)
  (for-each-row class-outfits /(gender ?g) /(class ?c) /(outfits ?outfits)
    (if (and (eq ?g ?gender) (eq ?c ?class))
        (then (bind ?suiting ?outfits) (break))))
  (check (substantial ?suiting))
  (one-outfit-of ?suiting))

; The outfit one of ?gender works in as ?job-kind; @nothing when his own clothes do.
(define-func (choose-work-outfit ?gender ?job-kind)
  (bind ?suiting @nothing)
  (for-each-row work-outfits /(job ?j) /(male ?male) /(female ?female)
    (if (eq ?j ?job-kind)
        (then (bind ?suiting (flip (eq ?gender female) ?female ?male)) (break))))
  (one-outfit-of ?suiting))

(define-func (undress ?h)
  (for-each ?article (attr-values ?h wear)
    (remove-attr-item ?h wear ?article)
    (set-attr ?article worn-on @unassigned)
    (set-hidden ?article @true)))

; ?h is dressed for the trade ?job-kind, when it has clothes of its own.
(define-func (dress-for-work ?h ?job-kind)
  (choose-work-outfit (attr ?h gender) ?job-kind): ?outfit
  (if (substantial ?outfit)
    (then
      (undress ?h)
      (dress ?h ?outfit))))
