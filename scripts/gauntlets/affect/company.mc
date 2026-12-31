; ----------------------------------------------------------------------------
; affect-company - friendship as the affect design has it (docs/knowledge_and_terms.md 4.4): contact ->
; warmth -> friend, one-sided and held while the liking holds; the liking fades only after
; k-warmth-fade-days with no contact (drift). Four pairs of men, each pair of one class:
;   lodgers  - two acquaintances lodging under one roof with an interest in common, so they meet and fit:
;              they come to like each other and class each other friends.
;   mates    - two friends lodging under one roof: while they keep meeting, they stay friends.
;   parted   - two friends living at opposite ends of the town, who met once and need never meet again:
;              half a year apart is no drift - the liking, and with it the friendship, holds. They are
;              judged once the run has lived to the July window.
;   strangers - two men living apart, never introduced: whether six months of the town bring them
;              together (a pub, the church, the job board) is the town's business, but neither holds the
;              other an acquaintance without having met him.
; Seeds state only; nothing here proposes; the validate func reads. The funcs are written once here and
; included by company-jump.mc.
; ----------------------------------------------------------------------------

(include "../talk/talk.mc")

; ?a and ?b know each other: each holds the other's name and work, so an acquaintance.
(define-func company-acquaint (?a ?b)
  (enter-mind ?a)
  (observe ?b): ?ca-other
  (begin-belief {?ca-other name (attr ?b name)})
  (begin-belief {?ca-other job (o /invent factory-worker)})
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
  (make-human ?home lower male))

(define-func company-startup ()
  (seed-property)
  (spatial (head (env-entities pub-building)) space /env): ?town
  (movement-nth-home ?town 0): ?lodging
  (movement-nth-home ?town 1): ?mates-lodging
  (talk-far-home ?lodging): ?far
  (movement-nth-home ?town 2): ?near
  (setup-cast lodger-a (company-man ?lodging))
  (setup-cast lodger-b (company-man ?lodging))
  (setup-cast mate-a (company-man ?mates-lodging))
  (setup-cast mate-b (company-man ?mates-lodging))
  (setup-cast parted-a (company-man ?near))
  (setup-cast parted-b (company-man ?far))
  (setup-cast stranger-a (company-man ?mates-lodging))
  (setup-cast stranger-b (company-man ?far))
  (initialize-minds)
  (talk-household ?lodging)
  (talk-household ?mates-lodging)
  (company-acquaint (setup-cast lodger-a) (setup-cast lodger-b))
  (company-acquaint (setup-cast lodger-b) (setup-cast lodger-a))
  (company-share-interest (setup-cast lodger-a) (setup-cast lodger-b) literature)
  (company-share-interest (setup-cast lodger-b) (setup-cast lodger-a) literature)
  (company-befriend (setup-cast mate-a) (setup-cast mate-b))
  (company-befriend (setup-cast mate-b) (setup-cast mate-a))
  (company-part (setup-cast parted-a) (setup-cast parted-b)))

; ?a and ?b met once: ?b, from his far home, stood by ?a long enough for each to know the other, then
; went home again, and neither will seek the other out.
(define-func company-part (?a ?b)
  (spatial ?b space /env): ?cp-home-room
  (relocate ?b (find-spot ?b /(on-floor-of (spatial ?a space /env)) /(near ?a)))
  (company-befriend ?a ?b)
  (company-befriend ?b ?a)
  (relocate ?b (find-spot ?b /(on-floor-of ?cp-home-room))))

; (company-holds ?who ?other ?label) - ?who holds ?other under ?label, in his own mind.
(define-func company-holds (?who ?other ?label)
  (enter-mind ?who)
  (substantial (any {@self ?label (debug-to-mind ?other)})): ?ch-held
  (exit-mind)
  ?ch-held)

; (company-kept ?who ?other) - ?who holds ?other a friend still, or likes him no longer: a quarrel may
; cool the liking, and the friendship goes with it.
(define-func company-kept (?who ?other)
  (enter-mind ?who)
  (bind ?ck-other (debug-to-mind ?other))
  (or (substantial (any {@self friend ?ck-other})) (none {@self like-feeling ?ck-other})): ?ck-kept
  (exit-mind)
  ?ck-kept)

; (company-met ?who ?other) - ?who has seen ?other: met, not only told of.
(define-func company-met (?who ?other)
  (enter-mind ?who)
  (bind ?cm-other (debug-to-mind ?other))
  (and (is-object ?cm-other) (perceived ?cm-other)): ?cm-met
  (exit-mind)
  ?cm-met)

; The month of the window the parted pair are judged in: July, half a year from the January one they
; meet in, a window being one week a quarter.
(define-const k-company-parted-month 7)

; (company-warm ?who ?other) - ?who likes or adores ?other.
(define-func company-warm (?who ?other)
  (or (company-holds ?who ?other like) (company-holds ?who ?other adore)))

(define-func company-validate ()
  (setup-cast lodger-a): ?lodger-a
  (setup-cast lodger-b): ?lodger-b
  (setup-cast mate-a): ?mate-a
  (setup-cast mate-b): ?mate-b
  (setup-cast parted-a): ?parted-a
  (setup-cast parted-b): ?parted-b
  (setup-cast stranger-a): ?stranger-a
  (setup-cast stranger-b): ?stranger-b
  (expect (or (company-holds ?lodger-a ?lodger-b friend) (company-holds ?lodger-b ?lodger-a friend))
          "company: lodgers who meet and fit never became friends")
  (expect (and (company-kept ?mate-a ?mate-b) (company-kept ?mate-b ?mate-a))
          "company: friends who keep meeting lost the friendship")
  (expect (>= (time month) k-company-parted-month) "company: the run never lived half a year")
  (expect (and (company-kept ?parted-a ?parted-b) (company-kept ?parted-b ?parted-a))
          "company: friends half a year apart lost the friendship while they liked each other")
  (expect (and (company-warm ?parted-a ?parted-b) (company-warm ?parted-b ?parted-a))
          "company: friends half a year apart lost their warmth")
  (expect (or (not (company-holds ?stranger-a ?stranger-b acquaintance)) (company-met ?stranger-a ?stranger-b))
          "company: a stranger holds the other an acquaintance without having met him")
  (expect (or (not (company-holds ?stranger-b ?stranger-a acquaintance)) (company-met ?stranger-b ?stranger-a))
          "company: a stranger holds the other an acquaintance without having met him"))

; Nothing is inhibited: the four pairs live their six months as the town does, the pubs, the church and
; the job board included.
(define-setup company
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  make company-startup)
