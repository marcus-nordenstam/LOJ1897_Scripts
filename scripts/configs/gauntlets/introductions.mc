; ----------------------------------------------------------------------------
; introductions - a mother at term with her elder child, just old enough to go about the house on
; his own (small-child-years), at home with her husband, the three of them one household.
; She bears the child and christens it, and the birth makes it her intent to introduce the newborn
; to her elder child and to its father: said to both at once, each pointed out to the other, the
; elder comes to hold the newborn as a brother or sister and the father as a son or daughter. The
; funcs are written once here and included by introductions-jump.mc and introductions-real.mc.
; ----------------------------------------------------------------------------

(include "movement.mc")
(include "../../macros/age-macros.mc")

; ?child is ?mother's and ?father's, born ?years ago: each holds the bond he stands in, and both
; parents know his name.
(define-func introductions-make-child (?home ?mother ?father ?years)
  (table-sample-weighted gender_dist value weight): ?gender
  (make-human ?home [k lower] ?gender): ?child
  (set-attr ?child parentless 0)
  (set-attr ?child birth-date (create-date (- (time year) ?years) (time month) (time day)))
  (refresh-age ?child)
  (enter-mind ?child)
  (begin-belief {@self mother (observe ?mother)})
  (begin-belief {@self father (observe ?father)})
  (exit-mind)
  (enter-mind ?mother)
  (observe ?child): ?known-child
  (begin-belief {@self (kin-label child ?gender) ?known-child})
  (begin-belief {?known-child name (attr ?child name)})
  (exit-mind)
  (enter-mind ?father)
  (observe ?child): ?fathered-child
  (begin-belief {@self (kin-label child ?gender) ?fathered-child})
  (begin-belief {?fathered-child name (attr ?child name)})
  (exit-mind)
  ?child)

; ?mother has carried ?father's child a full year: the child is due.
(define-func introductions-at-term (?mother ?father)
  (set-attr ?mother pregnant-when (create-date (- (time year) 1) (time month) (time day)))
  (set-attr ?mother pregnant-by ?father))

(define-func introductions-startup ()
  (seed_property)
  (spatial (head (env-entities [k pub-building])) space /env): ?town
  (movement-nth-home ?town 0): ?home
  (make-human ?home [k lower] [k male]): ?father
  (cast father ?father)
  (make-human ?home [k lower] [k female]): ?mother
  (cast mother ?mother)
  (enter-mind ?mother)
  (observe ?father): ?known-father
  (begin-belief {?known-father name (attr ?father name)})
  (exit-mind)
  (introductions-make-child ?home ?mother ?father (small-child-years)): ?elder
  (cast elder ?elder)
  (introductions-at-term ?mother ?father)
  (initialize-minds)
  (introductions-housemates ?father ?mother ?elder)
  (found-households))

; Each of the three knows the other two share his home, as the town's founders know theirs.
(define-func introductions-housemates (?father ?mother ?elder)
  (for-each ?ih-a [?father ?mother ?elder]
    (for-each ?ih-b [?father ?mother ?elder]
      (if (neq ?ih-a ?ih-b)
          (then (seed-housemate-half ?ih-a ?ih-b))))))

; Every child @self holds hers is one she knows by name.
(define-func introductions-children-named ()
  (bind @true ?named)
  (for-each ?bore (every {@self child ?})
    (if (unsubstantial (name ?bore.target)) (then (bind @false ?named))))
  ?named)

(define-func introductions-validate ()
  (cast mother): ?mother
  (cast elder): ?elder
  (cast father): ?father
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
