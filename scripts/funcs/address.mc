; ----------------------------------------------------------------------------
; address - how @self speaks of a man by name once the talk has named him and "he" or "she" would not
; do: his first name when he is @self's kin, family or in-law, a child, his partner, one @self holds a
; friend or closer, or an acquaintance he likes who stands no higher than he does; else his honorific and
; surname, "Mr Brennan", "Mrs Cooper", "Dr Dixon". Every line @self says
; carries it for each man it names (with-name-forms, funcs/utterance.mc).
; ----------------------------------------------------------------------------

; (term-of-reference ?person) - @true for ?person's first name; else the honorific kind said before his
; name (name-after-honorific); @nothing when @self holds nothing to tell which, and his full name is said.
; Kin, by blood or marriage, are named by their first names whatever they hold; an honorific the crown gave,
; or one a peer's child bears, comes before a child's or a friend's first name. A man he knows only from
; what he was told (told-of-only) is said by the name he was told: "this Thomas Baker", never "Mr Baker".
(define-func term-of-reference (?person)
  (bind ?honour (honour-honorific ?person))
  (cond (case (substantial (any {@self kinship ?person})) @true)
        (case (substantial ?honour) ?honour)
        (case (told-of-only ?person) @nothing)
        (case (or (matches ?person <a-child>) (substantial (any {@self friend ?person}))
                  (substantial (any {@self (flag-labels intimate-partner) ?person})))
              @true)
        (case (and (substantial (any <ever-acquainted @self ?person>))
                   (substantial (any {@self like-feeling|care-feeling|respect-feeling ?person}))
                   (= (class-above ?person) 0.0))
              @true)
        (else (what-honorific ?person))))

; (name-after-honorific ?person ?honorific) - the word @self says after ?honorific for ?person: his first name
; after Sir, or as a peer's child; his peerage's name, or his husband's, after a peer's honorific; else
; @nothing, and his surname is said.
(define-func name-after-honorific (?person ?honorific)
  (bind ?name (any /most-substantial <what-name ?person>))
  (bind ?peerage (what-rank ?person peerage))
  (cond (case (and (eq ?honorific sir-honorific) (substantial ?name)) (name-part /first ?name))
        (case (substantial ?peerage) ?peerage)
        (case (and (substantial (ranked-father ?person)) (substantial ?name)) (name-part /first ?name))
        (else @nothing)))

; What ?person holds under ?rank - an honour, a peerage's name - else her husband's, as @self holds
; them; @nothing for none.
(define-func what-rank (?person ?rank)
  (bind ?own (any /most-substantial {?person ?rank ?}))
  (bind ?married (any /most-substantial {?person spouse ?}))
  (bind ?his (flip (is-belief ?married) (any /most-substantial {?married.target ?rank ?}) @nothing))
  (cond (case (is-belief ?own) ?own.target)
        (case (is-belief ?his) ?his.target)
        (else @nothing)))

; ?person's father's honour when it gives his children an honorific of their own - a duke's or a
; marquess's sons and daughters, an earl's daughters; @nothing else.
(define-func ranked-father (?person)
  (bind ?fathered (any /most-substantial {?person father ?}))
  (bind ?his (flip (is-belief ?fathered) (any /most-substantial {?fathered.target honour ?}) @nothing))
  (bind ?honour (flip (is-belief ?his) ?his.target @nothing))
  (bind ?daughter (female ?person))
  (cond (case (or (eq ?honour duke) (eq ?honour marquess)) ?honour)
        (case (and ?daughter (eq ?honour earl)) ?honour)
        (else @nothing)))

; ?person is held a woman.
(define-func female (?person)
  (bind ?sex (any /most-substantial {?person gender ?}))
  (and (is-belief ?sex) (eq ?sex.target female)))

; The honorific the crown's honour gives ?person, or a peer's child bears: Sir for a knight or baronet,
; Lord for a peer, the Duke of for a duke; their wives Lady, the Duchess of; a duke's or marquess's
; son Lord, and his or an earl's daughter Lady. @nothing for none.
(define-func honour-honorific (?person)
  (bind ?honour (what-rank ?person honour))
  (bind ?woman (female ?person))
  (bind ?father (ranked-father ?person))
  (cond (case (eq ?honour duke) (flip ?woman duchess-honorific duke-honorific))
        (case (or (eq ?honour knight) (eq ?honour baronet)) (flip ?woman lady-honorific sir-honorific))
        (case (substantial ?honour) (flip ?woman lady-honorific lord-honorific))
        (case (substantial ?father) (flip ?woman lady-honorific lord-honorific))
        (else @nothing)))

; (office-title ?person) - the title @self calls ?person by, said alone before what he tells him: the
; honorific of an office @self holds him in, "Inspector"; @nothing for none.
(define-func office-title (?person)
  (bind ?title (what-honorific ?person))
  (flip (and (is-kind ?title) (is-a ?title office-honorific)) ?title @nothing))

; (vocative ?person) - what @self calls ?person, said alone to him: the title of an office he holds him in,
; "Inspector", "Doctor"; else the rank the crown gave him, "your grace" to a duke or a duchess, "my lord",
; "my lady"; else sir, or for a woman miss when he takes her for young and unmarried, else madam. @nothing
; when he holds neither office, rank nor sex.
(define-func vocative (?person)
  (bind ?title (office-title ?person))
  (bind ?honour (honour-honorific ?person))
  (bind ?sex (any /most-substantial {?person gender ?}))
  (cond (case (eq ?title doctor-honorific) doctor-vocative)
        (case (eq ?title reverend-honorific) reverend-vocative)
        (case (substantial ?title) ?title)
        (case (or (eq ?honour duke-honorific) (eq ?honour duchess-honorific)) grace-vocative)
        (case (eq ?honour lord-honorific) lord-vocative)
        (case (eq ?honour lady-honorific) lady-vocative)
        (case (not (is-belief ?sex)) @nothing)
        (case (eq ?sex.target male) sir-vocative)
        (case (and (young-to ?person) (unsubstantial (any <ever-spouse ?person ?>))) miss-vocative)
        (else madam-vocative)))

; (young-to ?person) - @self takes ?person for a young adult or younger, by the age he sees on her.
(define-func young-to (?person)
  (bind ?aged (any /most-substantial {?person age-band ?}))
  (cond (case (not (is-belief ?aged)) @false)
        (else (<= (from-age ?aged.target) (from-age young-adult)))))

; The honorific said before ?person's surname: his office's - a physician's Dr, a priest's the Reverend
; Mr, a constable's, a detective's Inspector, a professor's, an officer's rank - else his sex's and, for
; a woman, whether she is married; @nothing when @self holds neither. A surgeon is Mr, as English
; surgeons are.
(define-func what-honorific (?person)
  (bind ?held (any /most-substantial {?person job ?}))
  (bind ?job (flip (is-belief ?held) ?held.target @nothing))
  (bind ?ranked (any /most-substantial {?person army-rank ?}))
  (bind ?rank (flip (is-belief ?ranked) ?ranked.target @nothing))
  (bind ?sex (any /most-substantial {?person gender ?}))
  (cond (case (and (is-object ?job) (is-a ?job physician)) doctor-honorific)
        (case (and (is-object ?job) (is-a ?job priest)) reverend-honorific)
        (case (and (is-object ?job) (is-a ?job constable)) constable-honorific)
        (case (and (is-object ?job) (is-a ?job detective)) inspector-honorific)
        (case (and (is-object ?job) (is-a ?job professor)) professor-honorific)
        (case (eq ?rank colonel) colonel-honorific)
        (case (eq ?rank major) major-honorific)
        (case (eq ?rank captain) captain-honorific)
        (case (not (is-belief ?sex)) @nothing)
        (case (eq ?sex.target male) mister-honorific)
        (case (substantial (any <ever-spouse ?person ?>)) missus-honorific)
        (else miss-honorific)))
