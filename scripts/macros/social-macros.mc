; ----------------------------------------------------------------------------
; social_macros.mc - relationship-query define-macros.
;
;
; Whom a mind knows, and how well, is read off its bonds: {@self (closeness-labels <tier>) ?x}
; holds for anyone @self holds a bond with at least that close (acquaintance = knows them at
; all), and {@self (kinship-labels <group>..) ?x} for his relations by kinship group - birth-family,
; kin, family, in-laws. Both folds are declared on the bond labels in states.mon ((closeness <tier>),
; (kinship <group>..)).
; ----------------------------------------------------------------------------



; The education a man must hold to read and write.
(define-macro literacy-education-min () 0.30)

; Days after catching up with a friend before loneliness sends @self to him again.
(define-macro catch-up-interval-days () 1)

; The most a talk seats: an NPC's hail to a man in a full one is turned down.
(define-macro talk-size-max () 5)

; The most a talk holds before it is crowded: a man in one with more is not hailed (open-to-hail).
(define-macro k-talk-crowded-size () 4)

; How long a hail waits for its answer before it is given up (hail-task's opening).
(define-macro k-hail-answer-minutes () 2)

; The warmth @self feels toward a man on learning they share an interest.
(define-macro shared-interest-warmth () 0.4)





