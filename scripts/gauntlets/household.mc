; ----------------------------------------------------------------------------
; household - three homes, each its own household: a groom living with his mother, the bride he is
; pledged to living with her father across the street, and a mother at term with her husband. The
; bride and groom wed by the corpus's own acts and she comes to live in his home; the mother bears
; her child into hers. The laws: one household per home, every resident a member of it and of no
; other, and one of them its cook; the bride in her husband's household and home, and its cook
; once wed; the newborn in his mother's. The funcs are written once here and included by
; household-jump.mc, the week the wedding falls in, and household-real.mc, a morning, which judges
; all but the wedding.
; ----------------------------------------------------------------------------

(include "talk/talk.mc")

; ?who is betrothed to ?other.
(define-func household-betroth-half (?who ?other)
  (enter-mind ?who)
  (observe ?other): ?hb-other
  (seat-bond fiancee ?hb-other)
  (begin-belief {@self obligation {@self wed ?hb-other} ?hb-other})
  (exit-mind))

(define-func household-startup ()
  (seed-property)
  (spatial (head (env-entities pub-building)) space /env): ?town
  (movement-nth-home ?town 0): ?groom-home
  (movement-nth-home ?town 1): ?bride-home
  (movement-nth-home ?town 2): ?birth-home
  (make-human ?groom-home lower male): ?groom
  (setup-cast groom ?groom)
  (make-human ?groom-home lower female): ?groom-mother
  (setup-cast groom-mother ?groom-mother)
  (make-human ?bride-home lower female): ?bride
  (setup-cast bride ?bride)
  (make-human ?bride-home lower male): ?bride-father
  (setup-cast bride-father ?bride-father)
  (make-human ?birth-home lower male): ?father
  (setup-cast father ?father)
  (make-human ?birth-home lower female): ?mother
  (setup-cast mother ?mother)
  (introductions-at-term ?mother ?father)
  (household-knows-home ?bride ?groom ?groom-home)
  (household-knows-home ?groom ?bride ?bride-home)
  (founding-wedding-day (next-lived-date (time date)) k-founding-wedding-first-day 1 0): ?day
  (household-betroth-half ?groom ?bride)
  (household-betroth-half ?bride ?groom)
  (seed-wedding ?bride ?day)
  (initialize-minds)
  (talk-household ?groom-home)
  (talk-household ?bride-home)
  (talk-household ?birth-home)
  (found-households))

; The address of the home ?who believes he lives in, cut at its unit.
(define-func household-home-address (?who)
  (enter-mind ?who)
  (bind ?hha-lives (any /most-substantial {@self home ?}))
  (bind ?hha-address (flip (is-belief ?hha-lives) (address-household (address ?hha-lives.target)) @nothing))
  (exit-mind)
  ?hha-address)

; The households ?who knows himself a member of.
(define-func household-memberships (?who)
  (enter-mind ?who)
  (bind ?hm-n 0)
  (for-each ?hm-member (every {@self member-of ?})
    (if (is-a (kind ?hm-member.target) household) (then (+ ?hm-n 1): ?hm-n)))
  (exit-mind)
  ?hm-n)

; The child ?mother bore in the run, or @nothing.
(define-func household-newborn (?mother)
  (bind ?hn-baby @nothing)
  (for-each ?h (env-entities human)
    (if (and (= (attr ?h parentless) 0) (neq ?h ?mother))
        (then (bind ?hn-baby ?h) (break))))
  ?hn-baby)

; Whether the household of the home ?who believes he lives in is his own.
(define-func household-home-is-his (?who)
  (enter-mind ?who)
  (bind ?hhi-lives (any /most-substantial {@self home ?}))
  (bind ?hhi-his (and (is-belief ?hhi-lives) (= (household-at ?hhi-lives.target) (household-of @self))))
  (exit-mind)
  ?hhi-his)

; Every home its one household, every resident in it alone, one of them its cook. A home names one
; household, so men who share a home share it, and men who share a household share its home.
(define-func household-homes-validate ()
  (for-each ?a (env-entities human)
    (expect (= (household-memberships ?a) 1) "household: a man holds himself no member, or two")
    (household-of ?a): ?hv-household
    (bind ?hv-cook (bb-public-read ?hv-household bbk-cook))
    (expect (substantial ?hv-cook) "household: a household has no cook")
    (if (substantial ?hv-cook)
        (then (expect (= (household-of ?hv-cook) ?hv-household) "household: its cook is no member")))
    (expect (household-home-is-his ?a) "household: his home's household is not his - one home, two households, or two homes, one")))

; The mother's child, born in the run, in her household and home.
(define-func household-birth-validate ()
  (setup-cast mother): ?mother
  (expect (> (acts ?mother give-birth succ) 0) "household: the mother never gave birth")
  (household-newborn ?mother): ?baby
  (expect (substantial ?baby) "household: no child was born")
  (if (substantial ?baby)
      (then
        (expect (= (household-of ?baby) (household-of ?mother)) "household: the child is not in hers")
        (expect (= (household-home-address ?baby) (household-home-address ?mother)) "household: the child lives elsewhere"))))

; The newborn sleeps where it is laid, and walks nowhere to do it.
(define-func household-newborn-sleeps-validate ()
  (bind ?baby (household-newborn (setup-cast mother)))
  (if (substantial ?baby)
      (then
        (expect (> (acts ?baby SLEEP succ) 0) "household: the newborn never slept")
        (expect (= (acts ?baby WALK started) 0) "household: the newborn walked"))))

(define-func household-real-validate ()
  (household-homes-validate)
  (household-birth-validate))

(define-func household-validate ()
  (setup-cast groom): ?groom
  (setup-cast bride): ?bride
  (household-homes-validate)
  (household-birth-validate)
  (household-newborn-sleeps-validate)
  (expect (> (acts ?groom wed succ) 0) "household: the groom never wed")
  (expect (= (household-of ?bride) (household-of ?groom)) "household: the bride is not in his household")
  (expect (= (household-home-address ?bride) (household-home-address ?groom)) "household: the bride lives elsewhere")
  (expect (= (bb-public-read (household-of ?groom) bbk-cook) ?bride) "household: the bride does not cook"))

(define-setup household
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  presented mother
  make household-startup)
