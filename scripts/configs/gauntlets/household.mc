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

(include "introductions.mc")
(include "talk/talk.mc")

; ?who knows ?other by name and where he lives, ?home, every room of it, as a man who has called
; on a neighbour knows him.
(define-func household-knows-home (?who ?other ?home)
  (enter-mind ?who)
  (observe ?other): ?hk-other
  (observe ?home): ?hk-home
  (for-each ?hk-room (spatial ?home rooms /env)
    (observe ?hk-room))
  (begin-belief {?hk-other name (attr ?other name)})
  (begin-belief {?hk-other home ?hk-home})
  (exit-mind))

; ?who is betrothed to ?other, to wed on ?day.
(define-func household-betroth-half (?who ?other ?day)
  (enter-mind ?who)
  (observe ?other): ?hb-other
  (begin-belief {@self fiancee ?hb-other})
  (begin-belief {@self obligation {@self wed ?hb-other} ?hb-other})
  (begin-belief {@self wedding-day ?day})
  (exit-mind))

(define-func household-startup ()
  (seed_property)
  (spatial (head (env-entities [k pub-building])) space /env): ?town
  (movement-nth-home ?town 0): ?groom-home
  (movement-nth-home ?town 1): ?bride-home
  (movement-nth-home ?town 2): ?birth-home
  (make-human ?groom-home [k lower] [k male]): ?groom
  (cast groom ?groom)
  (make-human ?groom-home [k lower] [k female]): ?groom-mother
  (cast groom-mother ?groom-mother)
  (make-human ?bride-home [k lower] [k female]): ?bride
  (cast bride ?bride)
  (make-human ?bride-home [k lower] [k male]): ?bride-father
  (cast bride-father ?bride-father)
  (make-human ?birth-home [k lower] [k male]): ?father
  (cast father ?father)
  (make-human ?birth-home [k lower] [k female]): ?mother
  (cast mother ?mother)
  (introductions-at-term ?mother ?father)
  (household-knows-home ?bride ?groom ?groom-home)
  (household-knows-home ?groom ?bride ?bride-home)
  (founding-wedding-day (next-lived-date (time date)) (founding-wedding-first-day) 1 0): ?day
  (household-betroth-half ?groom ?bride ?day)
  (household-betroth-half ?bride ?groom ?day)
  (initialize-minds)
  (talk-household ?groom-home)
  (talk-household ?bride-home)
  (talk-household ?birth-home)
  (found-households))

; The address of the home ?who believes he lives in, cut at its unit.
(define-func household-home-address (?who)
  (enter-mind ?who)
  (bind (any {@self home ?}) ?hha-lives)
  (bind (flip (is-belief ?hha-lives) (address-household (address ?hha-lives.target)) @nothing) ?hha-address)
  (exit-mind)
  ?hha-address)

; The households ?who knows himself a member of.
(define-func household-memberships (?who)
  (enter-mind ?who)
  (bind 0 ?hm-n)
  (for-each ?hm-member (every {@self member-of ?})
    (if (is-a (kind ?hm-member.target) [k household]) (then (+ ?hm-n 1): ?hm-n)))
  (exit-mind)
  ?hm-n)

; The child ?mother bore in the run, or @nothing.
(define-func household-newborn (?mother)
  (bind @nothing ?hn-baby)
  (for-each ?h (env-entities [k human])
    (if (and (= (attr ?h parentless) 0) (neq ?h ?mother))
        (then (bind ?h ?hn-baby) (break))))
  ?hn-baby)

; Every home its one household, every resident in it alone, one of them its cook.
(define-func household-homes-validate ()
  (for-each ?a (env-entities [k human])
    (expect (= (household-memberships ?a) 1) "household: a man holds himself no member, or two")
    (bind (bb-public-read (household-of ?a) bbk-cook) ?hv-cook)
    (expect (substantial ?hv-cook) "household: a household has no cook")
    (if (substantial ?hv-cook)
        (then (expect (= (household-of ?hv-cook) (household-of ?a)) "household: its cook is no member")))
    (for-each ?b (env-entities [k human])
      (if (neq ?a ?b)
          (then
            (if (= (household-home-address ?a) (household-home-address ?b))
                (then (expect (= (household-of ?a) (household-of ?b)) "household: one home, two households"))
                (else (expect (neq (household-of ?a) (household-of ?b)) "household: two homes, one household"))))))))

; The mother's child, born in the run, in her household and home.
(define-func household-birth-validate ()
  (cast mother): ?mother
  (expect (> (acts ?mother give-birth succ) 0) "household: the mother never gave birth")
  (household-newborn ?mother): ?baby
  (expect (substantial ?baby) "household: no child was born")
  (if (substantial ?baby)
      (then
        (expect (= (household-of ?baby) (household-of ?mother)) "household: the child is not in hers")
        (expect (= (household-home-address ?baby) (household-home-address ?mother)) "household: the child lives elsewhere"))))

(define-func household-real-validate ()
  (household-homes-validate)
  (household-birth-validate))

(define-func household-validate ()
  (cast groom): ?groom
  (cast bride): ?bride
  (household-homes-validate)
  (household-birth-validate)
  (expect (> (acts ?groom wed succ) 0) "household: the groom never wed")
  (expect (= (household-of ?bride) (household-of ?groom)) "household: the bride is not in his household")
  (expect (= (household-home-address ?bride) (household-home-address ?groom)) "household: the bride lives elsewhere")
  (expect (= (bb-public-read (household-of ?groom) bbk-cook) ?bride) "household: the bride does not cook"))
