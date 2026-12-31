; ----------------------------------------------------------------------------
; introductions - a mother at term with her elder child, just old enough to go about the house on
; his own k-small-child-years, at home with her husband, the three of them one household.
; She bears the child and christens it, and the birth makes it her intent to introduce the newborn
; to her elder child and to its father: said to both at once, each pointed out to the other, the
; elder comes to hold the newborn as a brother or sister and the father as a son or daughter. The
; funcs are written once here and included by introductions-jump.mc and introductions-real.mc.
; ----------------------------------------------------------------------------

; ?child is ?mother's and ?father's, born ?years ago: each holds the bond he stands in, and both
; parents know his name.
(define-func introductions-make-child (?home ?mother ?father ?years)
  (table-sample-weighted gender-dist value weight): ?gender
  (make-human ?home lower ?gender): ?child
  (set-attr ?child parentless 0)
  (set-attr ?child birth-date (create-date (- (time year) ?years) (time month) (time day)))
  (refresh-age ?child)
  (enter-mind ?child)
  (seat-bond mother (observe ?mother))
  (seat-bond father (observe ?father))
  (exit-mind)
  (enter-mind ?mother)
  (observe ?child): ?known-child
  (seat-bond (kin-label child ?gender) ?known-child)
  (begin-belief {?known-child name (attr ?child name)})
  (exit-mind)
  (enter-mind ?father)
  (observe ?child): ?fathered-child
  (seat-bond (kin-label child ?gender) ?fathered-child)
  (begin-belief {?fathered-child name (attr ?child name)})
  (exit-mind)
  ?child)

(define-func introductions-startup ()
  (seed-property)
  (spatial (head (env-entities pub-building)) space /env): ?town
  (movement-nth-home ?town 0): ?home
  (make-human ?home lower male): ?father
  (setup-cast father ?father)
  (make-human ?home lower female): ?mother
  (setup-cast mother ?mother)
  (introductions-wed-half ?mother ?father)
  (introductions-wed-half ?father ?mother)
  (introductions-make-child ?home ?mother ?father k-small-child-years): ?elder
  (setup-cast elder ?elder)
  (introductions-at-term ?mother ?father)
  (initialize-minds)
  (introductions-housemates ?father ?mother ?elder)
  (found-households))

; ?one holds ?other as spouse, and knows the name.
(define-func introductions-wed-half (?one ?other)
  (enter-mind ?one)
  (observe ?other): ?iw-other
  (begin-belief {?iw-other name (attr ?other name)})
  (seat-bond spouse ?iw-other)
  (exit-mind))

; Each of the three knows the other two share his home, as the town's founders know theirs.
(define-func introductions-housemates (?father ?mother ?elder)
  (for-each ?ih-a [?father ?mother ?elder]
    (for-each ?ih-b [?father ?mother ?elder]
      (if (neq ?ih-a ?ih-b)
          (then (seed-housemate-half ?ih-a ?ih-b))))))

; Every child @self holds hers is one she knows by name.
(define-func introductions-children-named ()
  (bind ?named @true)
  (for-each ?bore (every {@self child ?})
    (if (unsubstantial (name ?bore.target)) (then (bind ?named @false))))
  ?named)

(define-func introductions-validate ()
  (setup-cast mother): ?mother
  (setup-cast elder): ?elder
  (setup-cast father): ?father
  (expect (> (acts ?mother give-birth succ) 0) "mother: never gave birth")
  (enter-mind ?mother)
  (expect (= (count (every {@self child ?})) 2) "mother: does not hold the newborn hers")
  (expect (introductions-children-named) "mother: does not know her newborn's name")
  (exit-mind)
  (expect (> (acts ?mother introduce succ) 1) "mother: never introduced the newborn to both")
  (enter-mind ?elder)
  (expect (substantial (any {@self sibling ?})) "elder: holds no brother or sister")
  (exit-mind)
  (enter-mind ?father)
  (expect (= (count (every {@self child ?})) 2) "father: does not hold the newborn his")
  (exit-mind))

; The three stay home for the birth and the introductions: the errands that would take the father or
; the elder out at the hour the mother introduces the newborn are inhibited.
(define-setup introductions
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  presented mother
  inhibit want-putter-driver want-work want-read-mail-driver want-drink-driver relapse-driver
  make introductions-startup)
