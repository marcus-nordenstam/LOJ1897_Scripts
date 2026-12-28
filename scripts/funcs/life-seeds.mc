; ----------------------------------------------------------------------------
; The life seeds: the STATES a startup gives its founders so that what follows is lived through the
; corpus's own acts - never a marriage or a parentage minted as done. Each enters the minds it
; seeds and never proposes.
;
; A seed leaves the FEELINGS the history before the run would have left, never the bond in their
; place: a betrothal is a courtship's outcome, so the pledged pair hold what courting left in each
; (seed-courtship), and a parent, a child or a sibling seated with no birth lived holds what the birth
; and a childhood left (seed-kin-history). A stance is seeded with (seed-stance ..), its scalar and its
; verb agreeing; nobody begins a stance verb bare. Founders who are neither pledged nor under one roof
; begin as strangers: the town is a new settlement, and what they come to feel is lived.
; ----------------------------------------------------------------------------


; seed-founding-match ?groom ?bride ?day - the two are pledged to wed on ?day: each is the other's
; fiancee and owes him the wedding, knows the other's name and that they share his home, and holds what
; their courtship left - a love match or a prudent one, drawn once for the pair by the groom's class.
(define-func seed-founding-match (?groom ?bride ?day)
  (enter-mind ?groom)
  (bind ?sfm-love (match-love-drawn))
  (exit-mind)
  (seed-match-half ?groom ?bride ?sfm-love)
  (seed-match-half ?bride ?groom ?sfm-love)
  (seed-wedding ?bride ?day))

(define-func seed-match-half (?self ?other ?love)
  (seed-housemate-half ?self ?other)
  (enter-mind ?self)
  (observe ?other): ?smh-other
  (begin-belief {@self fiancee ?smh-other}): ?smh-pledge
  (begin-belief {@self obligation {@self wed ?smh-other} ?smh-other})
  (seed-courtship ?smh-other ?love ?smh-pledge)
  (exit-mind))

; How often a match is a love match, by class: the middling and labouring sort chose, the propertied
; matched more by family arrangement.
(define-table match-love-chance (fields class chance)
  (record upper  0.35)
  (record middle 0.6)
  (record lower  0.7))

(define-const k-match-love-chance-unknown 0.6)

; (match-love-drawn) - whether @self's match was a love match, drawn by his class.
(define-func match-love-drawn ()
  (any /most-substantial {@self class-situation ?mld-class=@nothing})
  (chance (flip (table-match match-love-chance class ?mld-class chance ?mld-chance)
                ?mld-chance
                k-match-love-chance-unknown)))

; The share of his warmth of temper (compassion and enthusiasm, summed) that is the chance a side of a
; prudent match came to adore the other.
(define-const k-courtship-keen-share 0.3)

; How far the fit between the two (fit, -1..1) must lean to move his liking a band.
(define-const k-courtship-fit-band 0.5)

; How often a prudent match fancies the other.
(define-const k-prudent-fancy-chance 0.5)

; (seed-courtship ?other ?love ?cause) - what a courtship that ended in a pledge left in @self toward
; ?other. A love match adores him and desires him; a prudent one likes him, adores him only if keen,
; and fancies him at k-prudent-fancy-chance. Either cherishes and trusts him, and admires one of
; greater fortune. Their fit moves the liking a band either way between like and adore. Attraction
; only where @self is drawn to ?other's sex.
(define-func seed-courtship (?other ?love ?cause)
  (any /most-substantial {@self compassion ?sc-compassion=0.5})
  (any /most-substantial {@self enthusiasm ?sc-enthusiasm=0.5})
  (bind ?sc-adores (or ?love (chance (* k-courtship-keen-share (+ ?sc-compassion ?sc-enthusiasm)))))
  (bind ?sc-fit (fit ?other))
  (if (> ?sc-fit k-courtship-fit-band) (then (bind ?sc-adores @true)))
  (if (< ?sc-fit (- 0.0 k-courtship-fit-band)) (then (bind ?sc-adores @false)))
  (seed-stance ?other (flip ?sc-adores adore like) ?cause)
  (seed-stance ?other cherish ?cause)
  (seed-stance ?other trust ?cause)
  (if (> (fortune-gap ?other) k-envy-gap-min)
      (then (seed-stance ?other admire ?cause)))
  (any /most-substantial {@self gender ?sc-mine=@nothing})
  (any /most-substantial {?other gender ?sc-theirs=@nothing})
  (bind ?sc-drawn (drawn-to (and (substantial ?sc-mine) (= ?sc-mine ?sc-theirs))))
  (cond
    (case (not ?sc-drawn) @nothing)
    (case ?love (seed-stance ?other desire ?cause))
    (case (chance k-prudent-fancy-chance) (seed-stance ?other fancy ?cause))))

; How often a childhood with a parent, a child or a sibling went wrong: disliked, distrusted and feared
; however the birth stamped him.
(define-const k-kin-damaged-chance 0.1)

; What a childhood that went well left toward each kin bond, beside the birth's stamp: a parent trusted
; and looked up to, a child he raised and a sibling trusted.
(define-table seated-kin-stance (fields bond verb)
  (record parent  trust)
  (record parent  admire)
  (record child   trust)
  (record sibling trust))

; (seed-kin-history ?kin ?bond) - what a parent, a child or a sibling @self holds by ?bond, seated with
; no birth lived, holds as one born with it would: the birth's stamp (stamp-kin), and what a childhood
; together left - seated-kin-stance's rows, or at k-kin-damaged-chance a childhood that went wrong.
; Care is the stamp's whatever the childhood: it is stiff.
(define-func seed-kin-history (?kin ?bond)
  (stamp-kin ?kin ?bond)
  (if (chance k-kin-damaged-chance)
      (then
        (seed-stance ?kin dislike ?bond)
        (seed-stance ?kin distrust ?bond)
        (seed-stance ?kin wary ?bond))
      (else
        (for-each-row seated-kin-stance /(bond ?skh-row-bond) /(verb ?skh-verb)
          (if (substantial (any {@self ?skh-row-bond ?kin}))
              (then (seed-stance ?kin ?skh-verb ?bond)))))))

; What a seated tie beyond kin and partners - a cousin, an in-law, a workmate - is felt as on warmth
; per unit of fit.
(define-const k-seated-fit-warmth-felt 1.0)

; (seed-bond-history ?person ?bond) - what the history behind ?bond, a bond @self was seated in toward
; ?person with nothing lived, left in him: kin the birth and a childhood (seed-kin-history); a spouse, a
; betrothed or a lover the courtship that led to it (seed-courtship; a spouse's vow stamps its care as
; the bond is born); anyone else only what their fit makes of him.
(define-func seed-bond-history (?person ?bond)
  (cond
    (case (substantial (any {@self parent|child|sibling ?person}))
      (seed-kin-history ?person ?bond))
    (case (substantial (any {@self spouse|fiancee|lover ?person}))
      (seed-courtship ?person (match-love-drawn) ?bond))
    (else (feel-stance ?person warmth (* k-seated-fit-warmth-felt (fit ?person)) ?bond))))

; seed-wedding ?bride ?day - the wedding her family set for ?day: an occasion she hosts at her home,
; held on that day's occasion hours, as she would plan it.
(define-func seed-wedding (?bride ?day)
  (enter-mind ?bride)
  (o /invent wedding): ?sw-wedding
  (begin-belief {?sw-wedding host @self})
  (bind ?sw-home (any /most-substantial <what-home @self>))
  (if (substantial ?sw-home)
      (then (begin-belief {?sw-wedding venue ?sw-home})))
  (begin-belief {?sw-wedding held-on (occasion-held-on ?day k-occasion-start-hour k-occasion-end-hour)})
  (exit-mind))

; seed-housemate-half ?self ?other - ?self knows ?other's name and, when he has a home, that they
; share it.
(define-func seed-housemate-half (?self ?other)
  (enter-mind ?self)
  (observe ?other): ?shh-other
  (begin-belief {?shh-other name (attr ?other name)})
  (bind ?shh-home (any /most-substantial {@self home ?}))
  (if (is-belief ?shh-home)
      (then (begin-belief {?shh-other home ?shh-home.target})))
  (exit-mind))

; seed-founding-matches ?first-day ?days - in every unit the first man and the first woman under
; its roof are pledged to wed in the first window the run lives, ?first-day days into it, the
; weddings spread a day apart over ?days days.
(define-func seed-founding-matches (?first-day ?days)
  (next-lived-date (time date)): ?sfm-first
  (bind ?sfm-n 0)
  (for-each ?unit (env-entities residential-unit)
    (bind ?sfm-groom @nothing)
    (bind ?sfm-bride @nothing)
    (for-each ?h (env-entities human)
      (if (spatial ?h unit ?unit /env)
          (then
            (if (and (unsubstantial ?sfm-groom) (= (attr ?h gender) male))
                (then (bind ?sfm-groom ?h)))
            (if (and (unsubstantial ?sfm-bride) (= (attr ?h gender) female))
                (then (bind ?sfm-bride ?h))))))
    (if (and (substantial ?sfm-groom) (substantial ?sfm-bride))
        (then
          (seed-founding-match ?sfm-groom ?sfm-bride (founding-wedding-day ?sfm-first ?first-day ?days ?sfm-n))
          (bind ?sfm-n (+ ?sfm-n 1))))))

(define-func founding-wedding-day (?first ?first-day ?days ?n)
  (create-date (year ?first) (month ?first) (+ (day ?first) ?first-day (modulo ?n ?days))))
