; ----------------------------------------------------------------------------
; make-person - what makes a bare human entity a person: what his character table says of him, and
; everything else by chance. A character is one define-table in the content folder Merlin/human-tables,
;
;   (define-table <character> (fields attr value) (record name [n ..]) (record height-cm 184.0) ..)
;
; with a row for each attr he is designed with; GRYM's Editor writes the rows of his size, shape and looks and
; leaves the others as they are. Four rows are no plain attr: age, his years;
; class-situation and nationality, which he believes of himself; and wear, his outfit, one
; define-table under tables/outfits, innermost first:
;
;   (define-table <outfit> (fields kind variant color) (record shirt @nothing white) ..)
; ----------------------------------------------------------------------------

(include "human-traits.mc")
(include "human-shape.mc")
(include "person-looks.mc")
(include "age.mc")
(include "hands.mc")

; Rows of a character that are not written as an attr of their own.
(define-table character-rows-read-apart
  (fields attr)
  (record age)
  (record class-situation)
  (record nationality)
  (record wear))

; What is worked out from a person's other attrs, which a character may therefore not name.
(define-table worked-out-attrs
  (fields attr)
  (record height)
  (record girth)
  (record gait)
  (record age-band)
  (record age-span))

(define-func (names-attr ?table ?attr)
  (bind ?names @false)
  (for-each-row ?table /(attr ?named)
    (if (eq ?named ?attr) (then (bind ?names @true) (break))))
  ?names)

; What ?character says of ?attr, else ?otherwise; ?character may be @nothing.
(define-func (given ?character ?attr ?otherwise)
  (bind ?value ?otherwise)
  (if (substantial ?character)
    (then
      (for-each-row ?character /(attr ?named) /(value ?given)
        (if (eq ?named ?attr) (then (bind ?value ?given) (break))))))
  ?value)

(define-func (give-attrs ?h ?character)
  (if (substantial ?character)
    (then
      (for-each-row ?character /(attr ?attr) /(value ?value)
        (check (not (names-attr worked-out-attrs ?attr)))
        (if (not (names-attr character-rows-read-apart ?attr))
          (then (set-attr ?h ?attr ?value)))))))

; A day he was born on to be ?age years old today.
(define-func (birth-date-at-age ?age)
  (random-int 1 12): ?month
  (random-int 1 28): ?day
  (create-date (- (time year) ?age) ?month ?day): ?date
  (flip (< (age ?date) ?age) (create-date (- (time year) ?age 1) ?month ?day) ?date))

; ?h wears everything ?outfit lists, each on the body part its kind is worn on.
(define-func (dress ?h ?outfit)
  (if (substantial ?outfit)
    (then
      (for-each-row ?outfit /(kind ?kind) /(variant ?variant) /(color ?color)
        (stow-new ?h ?kind): ?article
        (if (substantial ?variant) (then (set-attr ?article presentation-variant ?variant)))
        (if (substantial ?color) (then (set-attr ?article color ?color)))
        (set-hidden ?article @false)
        (set-attr ?article worn-on (worn-on-part ?kind))
        (add-attr-item-unique ?h wear ?article)))))

; The character is written before what follows from it is worked out - his size's words, his shape,
; his band of age and gait - and again after, over what was dealt meanwhile.
(define-func (make-person ?h ?gender ?class ?nationality ?character)
  (set-attr ?h gender ?gender)
  (seed-human-genetics ?h ?gender @nothing @nothing)
  (seed-handwriting ?h ?class @nothing)
  (seed-human-vitals ?h)
  (given ?character age
    (+ k-founder-age-min (random-int 0 (- k-founder-age-max k-founder-age-min)))): ?age
  (set-attr ?h birth-date (birth-date-at-age ?age))
  (if (unsubstantial (given ?character name @nothing))
    (then (set-attr ?h name (sample-name ?gender ?nationality ?class))))
  (give-attrs ?h ?character)
  (if (unsubstantial (given ?character ancestry @nothing))
    (then (take-ancestry-of-skin ?h)))
  (name-looks ?h ?character)
  (embody ?h)
  (start-aging ?h)
  (give-attrs ?h ?character)
  (name-looks ?h ?character)
  (dress ?h (given ?character wear @nothing)))
