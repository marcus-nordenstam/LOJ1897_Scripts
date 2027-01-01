; ----------------------------------------------------------------------------
; family.mc - the families a mind knows of. A family is a mental object (concepts.mon family), a
; couple and their children, {<family> member <person>}: a spouse in it holds {X family <family>},
; a child born into it {X birth-family <family>}. A mind derives them from the kin and spouse bonds
; it holds, as each bond is born (reflexes/family-by-*.mc): a couple are spouses in one family, the
; husband's; a child is born into his mother's; brothers and sisters share theirs; a step-parent is
; a spouse in his step-child's. Two objects the bonds show to be one family merge, and a wedding
; merges two only when each partner has a child born into his own. A put-away wife leaves her
; husband's family and stays in her children's (reflexes/family-by-marriage-reflex.mc).
; Learning that a man is dead ends what is held of him (learn-of-death), his places in families
; with it.
; ----------------------------------------------------------------------------

; (family-of ?person) - the family ?person is a spouse in, as @self holds it, or @nothing.
(define-func (family-of ?person)
  (bind ?spouse-in (any /most-substantial {?person family ?}))
  (flip (is-belief ?spouse-in) ?spouse-in.target @nothing))

; (birth-family-of ?person) - the family ?person was born into, as @self holds it, or @nothing.
(define-func (birth-family-of ?person)
  (bind ?born-in (any /most-substantial {?person birth-family ?}))
  (flip (is-belief ?born-in) ?born-in.target @nothing))

; (has-spouse ?family) - @self holds someone a spouse in ?family.
(define-func (has-spouse ?family)
  (substantial (any {? family ?family})))

; (married ?a ?b) - @self holds ?a and ?b married.
(define-func (married ?a ?b)
  (substantial (any {?a spouse ?b})))

; (enter-family ?person ?family) - ?person is a spouse in ?family.
(define-func (enter-family ?person ?family)
  (if (neq (family-of ?person) ?family)
      (then (begin-belief {?person family ?family})))
  (if (unsubstantial (any {?family member ?person}))
      (then (begin-belief {?family member ?person}))))

; (bear-into ?person ?family) - ?person was born into ?family, and into no other.
(define-func (bear-into ?person ?family)
  (bind ?born-in (birth-family-of ?person))
  (if (and (substantial ?born-in) (neq ?born-in ?family))
      (then
        (end-belief {?person birth-family ?born-in})
        (end-belief {?born-in member ?person})))
  (if (neq ?born-in ?family)
      (then (begin-belief {?person birth-family ?family})))
  (if (unsubstantial (any {?family member ?person}))
      (then (begin-belief {?family member ?person}))))

; (merge-families ?kept ?merged) - ?merged is ?kept: its spouses, its children and its members are
; ?kept's, and nothing is held of ?merged any more.
(define-func (merge-families ?kept ?merged)
  (if (and (substantial ?merged) (neq ?kept ?merged))
      (then
        (for-each ?spouse-in (every {? family ?merged})
          (bind ?spouse ?spouse-in.subject)
          (end-belief ?spouse-in)
          (enter-family ?spouse ?kept))
        (for-each ?born-in (every {? birth-family ?merged})
          (bear-into ?born-in.subject ?kept))
        (for-each ?membership (every {?merged member ?})
          (if (unsubstantial (any {?kept member ?membership.target}))
              (then (begin-belief {?kept member ?membership.target}))))
        (end-beliefs-about ?merged))))

; (mother-of ?child) - the mother @self holds ?child to have, or @nothing.
(define-func (mother-of ?child)
  (pick (any /most-substantial {?child parent ?mother} (where (or (eq @o.label mother) (female @o.target))))
        /(substantial-pick ?mother) /(else-pick @nothing)))

; (may-be-spouse-in ?family ?person) - ?person may be a spouse in ?family: nobody is, or only his
; spouse is.
(define-func (may-be-spouse-in ?family ?person)
  (bind ?may @true)
  (for-each ?spouse-in (every {? family ?family})
    (if (and (neq ?spouse-in.subject ?person) (not (married ?person ?spouse-in.subject)))
        (then (bind ?may @false) (break))))
  ?may)

; (parent-in ?family ?person) - @self holds ?person the parent of a child born into ?family.
(define-func (parent-in ?family ?person)
  (substantial (any {?pi-child birth-family ?family} {?pi-child parent ?person})))

; (wed-families ?husband ?wife) - the couple are spouses in one family: the husband's, or a new one
; he founds, or hers when a child of his was born into it. Hers merges into his only when each has a
; child born into his own; a bride who has none in hers leaves it for his, and it stays as it was.
(define-func (wed-families ?husband ?wife)
  (bind ?his (family-of ?husband))
  (bind ?hers (family-of ?wife))
  (bind ?hers-is-his (flip (substantial ?hers) (parent-in ?hers ?husband) @false))
  (bind ?both-with-children (flip (and (substantial ?his) (substantial ?hers))
                                  (and (parent-in ?his ?husband) (parent-in ?hers ?wife))
                                  @false))
  (cond (case (substantial ?his) @nothing)
        (case ?hers-is-his (bind ?his ?hers))
        (else (bind ?his (o /invent family))))
  (if (or ?both-with-children ?hers-is-his)
      (then (merge-families ?his ?hers)))
  (enter-family ?husband ?his)
  (enter-family ?wife ?his))

; (parent-families ?child ?parent) - ?child is born into ?parent's family. His mother's family is
; his whatever was held of him before; his father's is, when no mother of his is held. A parent
; known in no family is a spouse in the child's, when it has no spouse but his own, or founds one.
(define-func (parent-families ?child ?parent)
  (bind ?mother (mother-of ?child))
  (bind ?decides (or (unsubstantial ?mother) (eq ?mother ?parent)))
  (bind ?born-in (birth-family-of ?child))
  (bind ?parents (family-of ?parent))
  (cond (case (substantial ?parents) @nothing)
        (case (and (substantial ?born-in) (may-be-spouse-in ?born-in ?parent)) (bind ?parents ?born-in))
        (case ?decides (bind ?parents (o /invent family)))
        (else @nothing))
  (if (substantial ?parents)
      (then (enter-family ?parent ?parents)))
  (if (and ?decides (substantial ?parents) (neq ?born-in ?parents))
      (then
        (if (and (substantial ?born-in) (not (has-spouse ?born-in)))
            (then (merge-families ?parents ?born-in))
            (else (bear-into ?child ?parents))))))

; (sibling-families ?a ?b ?always) - ?a and ?b were born into one family. Two families already held
; stay two when both have spouses (half-siblings), unless ?always (step-siblings, whose parents'
; families are one by the marriage).
(define-func (sibling-families ?a ?b ?always)
  (bind ?a-born-in (birth-family-of ?a))
  (bind ?b-born-in (birth-family-of ?b))
  (if (and (unsubstantial ?a-born-in) (unsubstantial ?b-born-in))
      (then
        (bind ?a-born-in (o /invent family))
        (bear-into ?a ?a-born-in)))
  (cond (case (unsubstantial ?a-born-in) (bear-into ?a ?b-born-in))
        (case (unsubstantial ?b-born-in) (bear-into ?b ?a-born-in))
        (case (eq ?a-born-in ?b-born-in) @nothing)
        (case (or ?always (not (has-spouse ?b-born-in))) (merge-families ?a-born-in ?b-born-in))
        (case (not (has-spouse ?a-born-in)) (merge-families ?b-born-in ?a-born-in))
        (else @nothing)))

; (step-families ?child ?step) - ?step is a spouse in the family ?child was born into: his own
; family, when he has one, and the child's are one.
(define-func (step-families ?child ?step)
  (bind ?born-in (birth-family-of ?child))
  (if (unsubstantial ?born-in)
      (then
        (bind ?born-in (o /invent family))
        (bear-into ?child ?born-in)))
  (bind ?steps (family-of ?step))
  (if (unsubstantial ?steps)
      (then (enter-family ?step ?born-in))
      (else (merge-families ?steps ?born-in))))

; (husband-in ?bond) - the husband of the couple a spouse bond names: {A husband B} names B, {A wife
; B} A, a plain spouse bond the one @self holds a man, else its subject.
(define-func (husband-in ?bond)
  (cond (case (eq ?bond.label husband) ?bond.target)
        (case (eq ?bond.label wife) ?bond.subject)
        (case (substantial (any <a-man ?bond.target>)) ?bond.target)
        (else ?bond.subject)))

; (wife-in ?bond) - the other of the couple a spouse bond names.
(define-func (wife-in ?bond)
  (flip (eq (husband-in ?bond) ?bond.subject) ?bond.target ?bond.subject))

; (wed-in-minds ?a ?b) - ?a and ?b are married, each in his own mind: a test's or a story's implant of a
; marriage made before it.
(define-func (wed-in-minds ?a ?b)
  (enter-mind ?a)
  (observe ?b): ?wim-b
  (seat-bond spouse ?wim-b)
  (exit-mind)
  (enter-mind ?b)
  (observe ?a): ?wim-a
  (seat-bond spouse ?wim-a)
  (exit-mind))
