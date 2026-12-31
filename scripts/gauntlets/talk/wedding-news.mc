; wedding-news - a father and his elder son attend a wedding held in a house while his daughter lies
; dead at home, found by his younger son. Nobody is set to carry the news: the younger son, her
; brother, comes to owe it to the rest of her family as he learns of it (kin tell kin,
; reflexes/death-news-reflex.mc), walks to the house and hails his father with it, the news his hail's very
; opening, so the father hears it before he answers the hail. The father, who loved her, grieves and
; leaves the wedding for her - his grief outbids his attending it - and goes to her; the brother who
; loved her grieves too, and neither makes small talk once the news is said. The elder son wished her ill:
; told of it, he does not grieve her and does not go to her. The funcs are written once here and
; included by wedding-news-jump.mc and wedding-news-real.mc.

(include "wedding.mc")

(define-const k-wedding-news-daughter-years 19)

(define-const k-wedding-news-finder-years 23)

(define-const k-wedding-news-estranged-years 27)

; ?man's care for ?other is the band ?verb names, as their history left it: love for the father and the
; younger son, wish-ill for the elder.
(define-func wedding-news-care (?man ?other ?verb)
  (enter-mind ?man)
  (seed-stance (observe ?other) ?verb)
  (exit-mind))

; A child of ?father's, of ?gender, born ?years ago, living at ?home: he holds him his son or daughter
; and the child holds him its father, each knowing the other's name.
(define-func wedding-news-make-child (?home ?father ?gender ?years)
  (make-human ?home lower ?gender): ?child
  (set-attr ?child parentless 0)
  (set-attr ?child birth-date (create-date (- (time year) ?years) (time month) (time day)))
  (refresh-age ?child)
  (enter-mind ?child)
  (observe ?father): ?wnmc-father
  (seat-bond father ?wnmc-father)
  (begin-belief {?wnmc-father name (attr ?father name)})
  (exit-mind)
  (enter-mind ?father)
  (observe ?child): ?wnmc-child
  (seat-bond (flip (eq ?gender female) daughter son) ?wnmc-child)
  (begin-belief {?wnmc-child name (attr ?child name)})
  (exit-mind)
  ?child)

; ?child holds ?other his brother or sister and knows his name, having seen him.
(define-func wedding-news-siblings (?child ?other)
  (enter-mind ?child)
  (observe ?other): ?wns-other
  (seat-bond (flip (eq (attr ?other gender) female) sister brother) ?wns-other)
  (begin-belief {?wns-other name (attr ?other name)})
  (exit-mind))

; ?finder knows the house the wedding is held in, its rooms and their doors, and has seen ?guest
; there.
(define-func wedding-news-knows-where (?finder ?guest ?house)
  (enter-mind ?finder)
  (for-each ?wnkw-room (spatial ?house rooms /env)
    (observe ?wnkw-room)
    (for-each ?wnkw-exit (spatial ?wnkw-room exits /env)
      (observe ?wnkw-exit)))
  (observe ?guest)
  (exit-mind))

; The room of ?rooms the wedding is kept in: the front room, whose door opens onto ?town, else the
; first room.
(define-func wedding-news-parlour (?rooms ?town)
  (bind ?parlour (nth 0 ?rooms))
  (for-each ?wnp-room ?rooms
    (for-each ?wnp-door (spatial ?wnp-room exits /env)
      (if (and (is-a ?wnp-door door) (substantial (spatial ?wnp-door beyond ?town /env)))
          (then (bind ?parlour ?wnp-room) (break)))))
  ?parlour)

(define-func wedding-news-startup ()
  (seed-property)
  (spatial (head (env-entities pub-building)) space /env): ?town
  (movement-nth-home ?town 0): ?house
  (spatial ?house rooms /env): ?rooms
  (check (>= (count ?rooms) 1))
  (make-human ?house lower female): ?host
  (setup-cast host ?host)
  (movement-nth-home ?town 1): ?home
  (make-human ?home lower male): ?father
  (setup-cast father ?father)
  (wedding-news-make-child ?home ?father female k-wedding-news-daughter-years): ?daughter
  (setup-cast daughter ?daughter)
  (wedding-news-make-child ?home ?father male k-wedding-news-finder-years): ?finder
  (setup-cast finder ?finder)
  (wedding-news-make-child ?home ?father male k-wedding-news-estranged-years): ?estranged
  (setup-cast estranged ?estranged)
  (wedding-news-siblings ?finder ?daughter)
  (wedding-news-siblings ?finder ?estranged)
  (wedding-news-siblings ?estranged ?daughter)
  (wedding-news-siblings ?estranged ?finder)
  (wedding-news-siblings ?daughter ?finder)
  (wedding-news-siblings ?daughter ?estranged)
  (bind ?parlour (wedding-news-parlour ?rooms ?town))
  (relocate ?father (find-spot ?father /(on-floor-of ?parlour)))
  (relocate ?estranged (find-spot ?estranged /(on-floor-of ?parlour)))
  (relocate ?finder (find-spot ?finder /(on-floor-of (spatial ?daughter space /env)) /(near ?daughter)))
  (initialize-minds)
  (wedding-news-care ?father ?daughter love)
  (wedding-news-care ?finder ?daughter love)
  (wedding-news-care ?estranged ?daughter wish-ill)
  (wedding-invite ?father ?host ?house)
  (wedding-invite ?estranged ?host ?house)
  (wedding-news-knows-where ?finder ?father ?house)
  (wedding-news-knows-where ?finder ?estranged ?house)
  (die ?daughter))

; (wedding-news-lines ?teller ?father) - how many lines ?teller said to ?father that told urgent news.
(define-func wedding-news-lines (?teller ?father)
  (enter-mind ?teller)
  (bind ?wnl-father (debug-to-mind ?father))
  (bind ?told 0)
  (for-each ?SAY (every {@self SAY ? ?wnl-father /succ /ever})
    (if (urgent-line ?SAY.target)
        (then (bind ?told (+ ?told 1)))))
  (exit-mind)
  ?told)

; (wedding-news-opened ?father) - a hail of ?father opened with the news.
(define-func wedding-news-opened (?father)
  (enter-mind ?father)
  (bind ?opened (substantial (any {? SAY (formulaic urgent-opening ?..) @self /succ /ever})))
  (exit-mind)
  ?opened)

; (wedding-news-went ?man ?dead) - ?man went to ?dead.
(define-func wedding-news-went (?man ?dead)
  (enter-mind ?man)
  (bind ?went (substantial (any {@self go-to (debug-to-mind ?dead) ? /succ /ever})))
  (exit-mind)
  ?went)

; (wedding-news-grieves ?man ?dead) - ?man grieves ?dead.
(define-func wedding-news-grieves (?man ?dead)
  (enter-mind ?man)
  (bind ?grieves (substantial (any {@self emotion grief (debug-to-mind ?dead) /ever})))
  (exit-mind)
  ?grieves)

; (wedding-news-knows-dead ?man ?dead) - ?man holds ?dead dead.
(define-func wedding-news-knows-dead (?man ?dead)
  (enter-mind ?man)
  (bind ?knows (substantial (any {(debug-to-mind ?dead) condition dead})))
  (exit-mind)
  ?knows)

; The laws: a hail of the father opened with the news, and his son said it to him at most once, and
; made no small talk; the father grieves, left the wedding and went to her; the elder son, who wished her
; ill, knows she is dead and neither grieves her nor went to her.
(define-func wedding-news-validate ()
  (setup-cast finder): ?finder
  (setup-cast father): ?father
  (setup-cast estranged): ?estranged
  (setup-cast daughter): ?daughter
  (expect (wedding-news-opened ?father) "wedding-news: no hail of the father opened with the news")
  (expect (<= (wedding-news-lines ?finder ?father) 1) "wedding-news: the son told his father twice")
  (expect (= (acts ?finder catch-up started) 0) "wedding-news: the grieving son made small talk")
  (expect (wedding-news-grieves ?father ?daughter) "wedding-news: the father does not grieve his daughter")
  (expect (> (acts ?father attend started) 0) "wedding-news: the father never attended the wedding")
  (expect (not (wedding-stayed ?father)) "wedding-news: the father never left the wedding")
  (expect (wedding-news-went ?father ?daughter) "wedding-news: the father never went to his daughter")
  (expect (wedding-news-knows-dead ?estranged ?daughter) "wedding-news: nobody told the elder son")
  (expect (not (wedding-news-grieves ?estranged ?daughter)) "wedding-news: the elder son grieves her")
  (expect (not (wedding-news-went ?estranged ?daughter)) "wedding-news: the elder son went to her"))

(define-setup wedding-news
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  presented finder
  inhibit feel-charitable-driver want-worship-driver plan-occasion-driver want-read-mail-driver
          want-putter-driver want-eat-out-pub-driver want-eat-out-restaurant-driver want-provisions-driver
          gamble-urge-driver bored-gamble-driver plan-impromptu-supper-driver idle-go-home-driver
          get-acquainted-driver want-drink-driver want-work
  make wedding-news-startup)
