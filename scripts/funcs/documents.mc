; ----------------------------------------------------------------------------
; A document's ENVELOPE: what is written on it about itself - the name it is signed with (its
; /author, an alias on a forged letter), whom it is addressed to (its /addressee) and the date it was
; written (its /dated, which WRITE stamps). A letter is said by these (things.mon: its anchors), so
; reader and writer both hold them, learnt the one way: the reader reading it (READ), the writer
; writing it (thinks/know-own-writing-think.mc).
; ----------------------------------------------------------------------------

; (pen ?sentence) - ?sentence as @self's hand puts it on paper or on a thing today. WRITE and SCRIBBLE pen
; alike.
(define-func pen (?sentence)
  (pen-by @self ?sentence (time date)))

; (pen-by ?writer ?sentence ?date) - ?sentence as ?writer's hand put it on paper on ?date: dated so and in his
; handwriting - the hand's kind and the aspects it is written with.
(define-func pen-by (?writer ?sentence ?date)
  (set-msg-rider (set-msg-rider ?sentence /(dated ?date)) /(handwriting (attr ?writer handwriting)
    (attr ?writer hand-slant) (attr ?writer hand-weight)
    (attr ?writer hand-letter-spacing) (attr ?writer hand-line-spacing)
    (attr ?writer hand-regularity))))

; (letter-reader ?msg) - whom @self writes ?msg for: the man he holds by the name its /addressee rider
; gives; @nothing for a writing addressed to nobody, or to no man he holds (an org, a notice).
(define-func letter-reader (?msg)
  (bind ?to (msg-rider ?msg /addressee))
  (bind ?reader @nothing)
  (if (substantial ?to)
      (then
        (bind ?named (any /most-substantial {? name ?to}))
        (if (is-belief ?named) (then (bind ?reader ?named.subject)))))
  ?reader)

; (learn-envelope ?doc ?msg ?date) - @self takes ?doc to be signed, addressed and dated as ?msg's
; riders say, and written on ?date. An unsigned or unaddressed document teaches neither.
(define-func learn-envelope (?doc ?msg ?date)
  (bind ?signed (msg-rider ?msg /author))
  (if (substantial ?signed)
      (then
        (o human ?signed): ?author
        (begin-belief {?doc author ?author})))
  (bind ?to (msg-rider ?msg /addressee))
  (if (substantial ?to)
      (then (begin-belief {?doc addressee ?to})))
  (if (substantial ?date)
      (then (begin-belief {?doc write-date ?date}))))

; (seems-blank ?doc) - as far as @self knows nothing is written on ?doc: he wrote nothing on it, and has
; seen no address on it, which every letter bears on its outside.
(define-func seems-blank (?doc)
  (and (none <wrote @self ?doc ?>) -{?doc destination ?}))
