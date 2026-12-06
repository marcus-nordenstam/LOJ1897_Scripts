; wedding-news - a father and his elder son attend a wedding held in a house while his daughter lies
; dead at home, found by his younger son. Nobody is set to carry the news: the younger son, her
; brother, comes to owe it to the rest of her family as he learns of it (kin tell kin,
; reflexes/death-news.mc), walks to the house and hails his father with it, the news his hail's very
; opening, so the father hears it before he answers the hail. The father, who loved her, grieves and
; leaves the wedding for her - his grief outbids his attending it - and goes to her; the brother who
; loved her grieves too, and neither makes small talk once the news is said. The elder son wished her ill:
; told of it, he does not grieve her and does not go to her. The funcs are written once here and
; included by wedding-news-jump.mc and wedding-news-real.mc.

(include "wedding.mc")

(define-const k-wedding-news-daughter-years 19)

(define-const k-wedding-news-finder-years 23)

(define-const k-wedding-news-estranged-years 27)

; The care the father and the younger son hold for her, love, and the elder son's, wish-ill.
(define-const k-wedding-news-loving-care 10.0)

(define-const k-wedding-news-estranged-care -10.0)

; ?man's care for ?other is ?care.
(define-func wedding-news-care (?man ?other ?care)
  (enter-mind ?man)
  (feel-stance (observe ?other) [k care] ?care)
  (exit-mind))

; A child of ?father's, of ?gender, born ?years ago, living at ?home: he holds him his son or daughter
; and the child holds him its father, each knowing the other's name.
(define-func wedding-news-make-child (?home ?father ?gender ?years)
  (make-human ?home [k lower] ?gender): ?child
  (set-attr ?child parentless 0)
  (set-attr ?child birth-date (create-date (- (time year) ?years) (time month) (time day)))
  (refresh-age ?child)
  (enter-mind ?child)
  (observe ?father): ?wnmc-father
  (begin-belief {@self father ?wnmc-father})
  (begin-belief {?wnmc-father name (attr ?father name)})
  (exit-mind)
  (enter-mind ?father)
  (observe ?child): ?wnmc-child
  (begin-belief {@self (flip (eq ?gender [k female]) daughter son) ?wnmc-child})
  (begin-belief {?wnmc-child name (attr ?child name)})
  (exit-mind)
  ?child)

; ?child holds ?other his brother or sister and knows his name, having seen him.
(define-func wedding-news-siblings (?child ?other)
  (enter-mind ?child)
  (observe ?other): ?wns-other
  (begin-belief {@self (flip (eq (attr ?other gender) [k female]) sister brother) ?wns-other})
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
  (bind (nth 0 ?rooms) ?parlour)
  (for-each ?wnp-room ?rooms
    (for-each ?wnp-door (spatial ?wnp-room exits /env)
      (if (and (is-a ?wnp-door [k door]) (substantial (spatial ?wnp-door beyond ?town /env)))
          (then (bind ?wnp-room ?parlour) (break)))))
  ?parlour)

(define-func wedding-news-startup ()
  (seed_property)
  (spatial (head (env-entities [k pub-building])) space /env): ?town
  (movement-nth-home ?town 0): ?house
  (spatial ?house rooms /env): ?rooms
  (check (>= (count ?rooms) 1))
  (make-human ?house [k lower] [k female]): ?host
  (cast host ?host)
  (movement-nth-home ?town 1): ?home
  (make-human ?home [k lower] [k male]): ?father
  (cast father ?father)
  (wedding-news-make-child ?home ?father [k female] k-wedding-news-daughter-years): ?daughter
  (cast daughter ?daughter)
  (wedding-news-make-child ?home ?father [k male] k-wedding-news-finder-years): ?finder
  (cast finder ?finder)
  (wedding-news-make-child ?home ?father [k male] k-wedding-news-estranged-years): ?estranged
  (cast estranged ?estranged)
  (wedding-news-siblings ?finder ?daughter)
  (wedding-news-siblings ?finder ?estranged)
  (wedding-news-siblings ?estranged ?daughter)
  (wedding-news-siblings ?estranged ?finder)
  (wedding-news-siblings ?daughter ?finder)
  (wedding-news-siblings ?daughter ?estranged)
  (bind (wedding-news-parlour ?rooms ?town) ?parlour)
  (relocate ?father (find-spot ?father [/on_floor_of ?parlour]))
  (relocate ?estranged (find-spot ?estranged [/on_floor_of ?parlour]))
  (relocate ?finder (find-spot ?finder [/on_floor_of (spatial ?daughter space /env)] [/near ?daughter]))
  (initialize-minds)
  (wedding-news-care ?father ?daughter k-wedding-news-loving-care)
  (wedding-news-care ?finder ?daughter k-wedding-news-loving-care)
  (wedding-news-care ?estranged ?daughter k-wedding-news-estranged-care)
  (wedding-invite ?father ?host ?house)
  (wedding-invite ?estranged ?host ?house)
  (wedding-news-knows-where ?finder ?father ?house)
  (wedding-news-knows-where ?finder ?estranged ?house)
  (die ?daughter))

; (wedding-news-lines ?teller ?father) - how many lines ?teller said to ?father that told urgent news.
(define-func wedding-news-lines (?teller ?father)
  (enter-mind ?teller)
  (bind (debug-to-mind ?father) ?wnl-father)
  (bind 0 ?told)
  (for-each ?SAY (every {@self SAY ? ?wnl-father /succ /ever})
    (if (urgent-line ?SAY.target)
        (then (bind (+ ?told 1) ?told))))
  (exit-mind)
  ?told)

; (wedding-news-opened ?father) - a hail of ?father opened with the news.
(define-func wedding-news-opened (?father)
  (enter-mind ?father)
  (bind (substantial (any {? SAY (formulaic opening-phrase urgent_news ?..) @self /succ /ever})) ?opened)
  (exit-mind)
  ?opened)

; (wedding-news-went ?man ?dead) - ?man went to ?dead.
(define-func wedding-news-went (?man ?dead)
  (enter-mind ?man)
  (bind (substantial (any {@self go-to (debug-to-mind ?dead) ? /succ /ever})) ?went)
  (exit-mind)
  ?went)

; (wedding-news-grieves ?man ?dead) - ?man grieves ?dead.
(define-func wedding-news-grieves (?man ?dead)
  (enter-mind ?man)
  (bind (substantial (any {@self emotion [k grief] (debug-to-mind ?dead) /ever})) ?grieves)
  (exit-mind)
  ?grieves)

; (wedding-news-knows-dead ?man ?dead) - ?man holds ?dead dead.
(define-func wedding-news-knows-dead (?man ?dead)
  (enter-mind ?man)
  (bind (substantial (any {(debug-to-mind ?dead) condition [k dead]})) ?knows)
  (exit-mind)
  ?knows)

; The laws: a hail of the father opened with the news, and his son said it to him at most once, and
; made no small talk; the father grieves, left the wedding and went to her; the elder son, who wished her
; ill, knows she is dead and neither grieves her nor went to her.
(define-func wedding-news-validate ()
  (cast finder): ?finder
  (cast father): ?father
  (cast estranged): ?estranged
  (cast daughter): ?daughter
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
