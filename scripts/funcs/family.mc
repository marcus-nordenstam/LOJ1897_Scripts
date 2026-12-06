; ----------------------------------------------------------------------------
; family.mc - the families a mind knows of. A family is a mental object (concepts.mon family), a
; couple and their children, {<family> member <person>}: a spouse in it holds {X family <family>},
; a child born into it {X birth-family <family>}. A mind derives them from the kin and spouse bonds
; it holds, as each bond is born (reflexes/family-by-*.mc): a couple are spouses in one family, the
; husband's; a child is born into his mother's; brothers and sisters share theirs; a step-parent is
; a spouse in his step-child's. Two objects the bonds show to be one family merge, and a wedding
; merges two only when each partner has a child born into his own. A put-away wife leaves her
; husband's family and stays in her children's (reflexes/family-by-marriage.mc).
; Learning that a man is dead ends what is held of him (learn-of-death), his places in families
; with it.
; ----------------------------------------------------------------------------

; (family-of ?person) - the family ?person is a spouse in, as @self holds it, or @nothing.
(define-func family-of (?person)
  (bind (any {?person family ?}) ?spouse-in)
  (flip (is-belief ?spouse-in) ?spouse-in.target @nothing))

; (birth-family-of ?person) - the family ?person was born into, as @self holds it, or @nothing.
(define-func birth-family-of (?person)
  (bind (any {?person birth-family ?}) ?born-in)
  (flip (is-belief ?born-in) ?born-in.target @nothing))

; (has-spouse ?family) - @self holds someone a spouse in ?family.
(define-func has-spouse (?family)
  (substantial (any {? family ?family})))

; (married ?a ?b) - @self holds ?a and ?b married.
(define-func married (?a ?b)
  (substantial (any {?a spouse ?b})))

; (enter-family ?person ?family) - ?person is a spouse in ?family.
(define-func enter-family (?person ?family)
  (if (neq (family-of ?person) ?family)
      (then (begin-belief {?person family ?family})))
  (if (unsubstantial (any {?family member ?person}))
      (then (begin-belief {?family member ?person}))))

; (bear-into ?person ?family) - ?person was born into ?family, and into no other.
(define-func bear-into (?person ?family)
  (bind (birth-family-of ?person) ?born-in)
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
(define-func merge-families (?kept ?merged)
  (if (and (substantial ?merged) (neq ?kept ?merged))
      (then
        (for-each ?spouse-in (every {? family ?merged})
          (bind ?spouse-in.subject ?spouse)
          (end-belief ?spouse-in)
          (enter-family ?spouse ?kept))
        (for-each ?born-in (every {? birth-family ?merged})
          (bear-into ?born-in.subject ?kept))
        (for-each ?membership (every {?merged member ?})
          (if (unsubstantial (any {?kept member ?membership.target}))
              (then (begin-belief {?kept member ?membership.target}))))
        (end-beliefs-about ?merged))))

; (mother-of ?child) - the mother @self holds ?child to have, or @nothing.
(define-func mother-of (?child)
  (bind @nothing ?mother)
  (for-each ?parented (every {?child parent ?})
    (if (or (eq ?parented.label mother) (female ?parented.target))
        (then (bind ?parented.target ?mother) (break))))
  ?mother)

; (may-be-spouse-in ?family ?person) - ?person may be a spouse in ?family: nobody is, or only his
; spouse is.
(define-func may-be-spouse-in (?family ?person)
  (bind @true ?may)
  (for-each ?spouse-in (every {? family ?family})
    (if (and (neq ?spouse-in.subject ?person) (not (married ?person ?spouse-in.subject)))
        (then (bind @false ?may) (break))))
  ?may)

; (parent-in ?family ?person) - @self holds ?person the parent of a child born into ?family.
(define-func parent-in (?family ?person)
  (bind @false ?parent)
  (for-each ?born-in (every {? birth-family ?family})
    (if (substantial (any {?born-in.subject parent ?person}))
        (then (bind @true ?parent) (break))))
  ?parent)

; (wed-families ?husband ?wife) - the couple are spouses in one family: the husband's, or a new one
; he founds, or hers when a child of his was born into it. Hers merges into his only when each has a
; child born into his own; a bride who has none in hers leaves it for his, and it stays as it was.
(define-func wed-families (?husband ?wife)
  (bind (family-of ?husband) ?his)
  (bind (family-of ?wife) ?hers)
  (bind (flip (substantial ?hers) (parent-in ?hers ?husband) @false) ?hers-is-his)
  (bind (flip (and (substantial ?his) (substantial ?hers))
              (and (parent-in ?his ?husband) (parent-in ?hers ?wife))
              @false)
        ?both-with-children)
  (cond (case (substantial ?his) @nothing)
        (case ?hers-is-his (bind ?hers ?his))
        (else (bind (o /invent [k family]) ?his)))
  (if (or ?both-with-children ?hers-is-his)
      (then (merge-families ?his ?hers)))
  (enter-family ?husband ?his)
  (enter-family ?wife ?his))

; (parent-families ?child ?parent) - ?child is born into ?parent's family. His mother's family is
; his whatever was held of him before; his father's is, when no mother of his is held. A parent
; known in no family is a spouse in the child's, when it has no spouse but his own, or founds one.
(define-func parent-families (?child ?parent)
  (bind (mother-of ?child) ?mother)
  (bind (or (unsubstantial ?mother) (eq ?mother ?parent)) ?decides)
  (bind (birth-family-of ?child) ?born-in)
  (bind (family-of ?parent) ?parents)
  (cond (case (substantial ?parents) @nothing)
        (case (and (substantial ?born-in) (may-be-spouse-in ?born-in ?parent)) (bind ?born-in ?parents))
        (case ?decides (bind (o /invent [k family]) ?parents))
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
(define-func sibling-families (?a ?b ?always)
  (bind (birth-family-of ?a) ?a-born-in)
  (bind (birth-family-of ?b) ?b-born-in)
  (if (and (unsubstantial ?a-born-in) (unsubstantial ?b-born-in))
      (then
        (bind (o /invent [k family]) ?a-born-in)
        (bear-into ?a ?a-born-in)))
  (cond (case (unsubstantial ?a-born-in) (bear-into ?a ?b-born-in))
        (case (unsubstantial ?b-born-in) (bear-into ?b ?a-born-in))
        (case (eq ?a-born-in ?b-born-in) @nothing)
        (case (or ?always (not (has-spouse ?b-born-in))) (merge-families ?a-born-in ?b-born-in))
        (case (not (has-spouse ?a-born-in)) (merge-families ?b-born-in ?a-born-in))
        (else @nothing)))

; (step-families ?child ?step) - ?step is a spouse in the family ?child was born into: his own
; family, when he has one, and the child's are one.
(define-func step-families (?child ?step)
  (bind (birth-family-of ?child) ?born-in)
  (if (unsubstantial ?born-in)
      (then
        (bind (o /invent [k family]) ?born-in)
        (bear-into ?child ?born-in)))
  (bind (family-of ?step) ?steps)
  (if (unsubstantial ?steps)
      (then (enter-family ?step ?born-in))
      (else (merge-families ?steps ?born-in))))

; (husband-in ?bond) - the husband of the couple a spouse bond names: {A husband B} names B, {A wife
; B} A, a plain spouse bond the one @self holds a man, else its subject.
(define-func husband-in (?bond)
  (cond (case (eq ?bond.label husband) ?bond.target)
        (case (eq ?bond.label wife) ?bond.subject)
        (case (substantial (any {?bond.target gender [k male]})) ?bond.target)
        (else ?bond.subject)))

; (wife-in ?bond) - the other of the couple a spouse bond names.
(define-func wife-in (?bond)
  (flip (eq (husband-in ?bond) ?bond.subject) ?bond.target ?bond.subject))

; (wed-in-minds ?a ?b) - ?a and ?b are married, each in his own mind: a test's or a setup's implant of a
; marriage made before it.
(define-func wed-in-minds (?a ?b)
  (enter-mind ?a)
  (observe ?b): ?wim-b
  (begin-belief {@self spouse ?wim-b})
  (exit-mind)
  (enter-mind ?b)
  (observe ?a): ?wim-a
  (begin-belief {@self spouse ?wim-a})
  (exit-mind))
