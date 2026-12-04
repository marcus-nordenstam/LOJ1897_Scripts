; ----------------------------------------------------------------------------
; affect-company - friendship as the affect plan has it (affect_and_reasons_plan.md 2.1, 11): contact
; -> warmth -> friend, one-sided and held while they keep meeting; drift when they stop. Four pairs of
; men, each pair of one class:
;   lodgers  - two acquaintances lodging under one roof with an interest in common, so they meet and fit:
;              they come to like each other and class each other friends.
;   mates    - two friends lodging under one roof: while they keep meeting, they stay friends.
;   parted   - two friends living at opposite ends of the town, who met once and need never meet again:
;              past k-friend-contact-days without a talk the friendship lapses, the warmth held (drift).
;              The town may bring them together again (a pub, the church), and a talk keeps it. They are
;              judged once the run has lived to the July window, the first past the contact days.
;   strangers - two men living apart, never introduced: whether six months of the town bring them
;              together (a pub, the church, the job board) is the town's business, but neither holds the
;              other an acquaintance without having met him.
; Seeds state only; nothing here proposes; the validate func reads. The funcs are written once here and
; included by company-jump.mc.
; ----------------------------------------------------------------------------

(include "../gauntlet-helpers.mc")
(include "../talk/talk.mc")

; ?a and ?b know each other: each holds the other an acquaintance, by name.
(define-func company-acquaint (?a ?b)
  (enter-mind ?a)
  (observe ?b): ?ca-other
  (begin-belief {?ca-other name (attr ?b name)})
  (begin-belief {@self acquaintance ?ca-other})
  (exit-mind))

; ?who holds an interest in ?domain, and knows ?other does too.
(define-func company-share-interest (?who ?other ?domain)
  (enter-mind ?who)
  (begin-belief {@self interest ?domain})
  (observe ?other): ?cs-other
  (begin-belief {?cs-other interest ?domain})
  (exit-mind))

; ?a holds ?b a friend, as a friendship is held (debug-befriend).
(define-func company-befriend (?a ?b)
  (enter-mind ?a)
  (observe ?b): ?cb-other
  (begin-belief {?cb-other name (attr ?b name)})
  (debug-befriend ?cb-other)
  (exit-mind))

; (company-man ?home) - a lower-class man living in ?home.
(define-func company-man (?home)
  (make-human ?home [k lower] [k male]))

(define-func company-startup ()
  (seed_property)
  (spatial (head (env-entities [k pub-building])) space /env): ?town
  (movement-nth-home ?town 0): ?lodging
  (movement-nth-home ?town 1): ?mates-lodging
  (talk-far-home ?lodging): ?far
  (movement-nth-home ?town 2): ?near
  (cast lodger-a (company-man ?lodging))
  (cast lodger-b (company-man ?lodging))
  (cast mate-a (company-man ?mates-lodging))
  (cast mate-b (company-man ?mates-lodging))
  (cast parted-a (company-man ?near))
  (cast parted-b (company-man ?far))
  (cast stranger-a (company-man ?mates-lodging))
  (cast stranger-b (company-man ?far))
  (initialize-minds)
  (company-acquaint (cast lodger-a) (cast lodger-b))
  (company-acquaint (cast lodger-b) (cast lodger-a))
  (company-share-interest (cast lodger-a) (cast lodger-b) [k literature])
  (company-share-interest (cast lodger-b) (cast lodger-a) [k literature])
  (company-befriend (cast mate-a) (cast mate-b))
  (company-befriend (cast mate-b) (cast mate-a))
  (company-part (cast parted-a) (cast parted-b)))

; ?a and ?b met once: ?b, from his far home, stood by ?a long enough for each to know the other, then
; went home again, and neither will seek the other out.
(define-func company-part (?a ?b)
  (spatial ?b space /env): ?cp-home-room
  (relocate ?b (find-spot ?b [/on_floor_of (spatial ?a space /env)] [/near ?a]))
  (company-befriend ?a ?b)
  (company-befriend ?b ?a)
  (relocate ?b (find-spot ?b [/on_floor_of ?cp-home-room])))

; (company-holds ?who ?other ?label) - ?who holds ?other under ?label, in his own mind.
(define-func company-holds (?who ?other ?label)
  (enter-mind ?who)
  (substantial (any {@self ?label (debug-to-mind ?other)})): ?ch-held
  (exit-mind)
  ?ch-held)

; (company-kept ?who ?other) - ?who holds ?other a friend still, or they have not talked within
; k-friend-contact-days: lodging together is no promise of a talk.
(define-func company-kept (?who ?other)
  (enter-mind ?who)
  (bind (debug-to-mind ?other) ?ck-other)
  (or (substantial (any {@self friend ?ck-other})) (not (in-touch ?ck-other))): ?ck-kept
  (exit-mind)
  ?ck-kept)

; (company-met ?who ?other) - ?who has seen ?other: met, not only told of.
(define-func company-met (?who ?other)
  (enter-mind ?who)
  (bind (debug-to-mind ?other) ?cm-other)
  (and (is-object ?cm-other) (perceived ?cm-other)): ?cm-met
  (exit-mind)
  ?cm-met)

; (company-lapsed ?who ?other) - ?who holds ?other a friend no longer, or they have talked within
; k-friend-contact-days: a friendship lasts only while they keep meeting.
(define-func company-lapsed (?who ?other)
  (enter-mind ?who)
  (bind (debug-to-mind ?other) ?cl-other)
  (or (unsubstantial (any {@self friend ?cl-other})) (in-touch ?cl-other)): ?cl-lapsed
  (exit-mind)
  ?cl-lapsed)

; The month of the first jump window past k-friend-contact-days from the January one the parted pair
; meet in: July, a window being one week a quarter.
(define-const k-company-drifted-month 7)

; (company-warm ?who ?other) - ?who likes or adores ?other.
(define-func company-warm (?who ?other)
  (or (company-holds ?who ?other like) (company-holds ?who ?other adore)))

(define-func company-validate ()
  (cast lodger-a): ?lodger-a
  (cast lodger-b): ?lodger-b
  (cast mate-a): ?mate-a
  (cast mate-b): ?mate-b
  (cast parted-a): ?parted-a
  (cast parted-b): ?parted-b
  (cast stranger-a): ?stranger-a
  (cast stranger-b): ?stranger-b
  (expect (or (company-holds ?lodger-a ?lodger-b friend) (company-holds ?lodger-b ?lodger-a friend))
          "company: lodgers who meet and fit never became friends")
  (expect (and (company-kept ?mate-a ?mate-b) (company-kept ?mate-b ?mate-a))
          "company: friends who keep meeting lost the friendship")
  (expect (>= (time month) k-company-drifted-month) "company: the run never lived past the parted pair's contact days")
  (expect (and (company-lapsed ?parted-a ?parted-b) (company-lapsed ?parted-b ?parted-a))
          "company: friends parted past the contact days with no talk are friends still")
  (expect (and (company-warm ?parted-a ?parted-b) (company-warm ?parted-b ?parted-a))
          "company: the parted lost their warmth with the friendship")
  (expect (or (not (company-holds ?stranger-a ?stranger-b acquaintance)) (company-met ?stranger-a ?stranger-b))
          "company: a stranger holds the other an acquaintance without having met him")
  (expect (or (not (company-holds ?stranger-b ?stranger-a acquaintance)) (company-met ?stranger-b ?stranger-a))
          "company: a stranger holds the other an acquaintance without having met him"))
