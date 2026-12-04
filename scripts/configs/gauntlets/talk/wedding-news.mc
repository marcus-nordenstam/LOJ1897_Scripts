; wedding-news - a father attends a wedding held in a house while his grown daughter lies dead at
; home. A neighbour who found her owes him the news: he walks to the house and hails him with it, the
; news his hail's very opening, so the father hears it before he answers the hail. The father grieves
; and leaves the wedding for her - his grief outbids his attending it - and goes to her. The news is
; said once. The funcs are written once here and included by wedding-news-jump.mc and
; wedding-news-real.mc.

(include "wedding.mc")

(define-const k-wedding-news-daughter-years 19)

; ?daughter, born ?years ago, is ?father's: he holds her his daughter and knows her name.
(define-func wedding-news-make-daughter (?home ?father ?years)
  (make-human ?home [k lower] [k female]): ?daughter
  (set-attr ?daughter parentless 0)
  (set-attr ?daughter birth-date (create-date (- (time year) ?years) (time month) (time day)))
  (refresh-age ?daughter)
  (enter-mind ?daughter)
  (begin-belief {@self father (observe ?father)})
  (exit-mind)
  (enter-mind ?father)
  (observe ?daughter): ?wnmd-daughter
  (begin-belief {@self daughter ?wnmd-daughter})
  (begin-belief {?wnmd-daughter name (attr ?daughter name)})
  (exit-mind)
  ?daughter)

; ?neighbour found ?daughter dead and owes ?father the news: he has seen her body, knows her by name,
; knows where her father is, and knows the house the wedding is held in, its rooms and their doors.
(define-func wedding-news-owe-news (?neighbour ?daughter ?father ?house)
  (enter-mind ?neighbour)
  (for-each ?wnon-room (spatial ?house rooms /env)
    (observe ?wnon-room)
    (for-each ?wnon-exit (spatial ?wnon-room exits /env)
      (observe ?wnon-exit)))
  (observe ?daughter): ?wnon-daughter
  (begin-belief {?wnon-daughter name (attr ?daughter name)})
  (observe ?father): ?wnon-father
  (begin-belief {@self obligation {@self SAY (msg /utterable {?wnon-daughter condition [k dead]}) ?wnon-father}
                       ?wnon-father})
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
  (wedding-news-make-daughter ?home ?father k-wedding-news-daughter-years): ?daughter
  (cast daughter ?daughter)
  (make-human ?home [k lower] [k male]): ?neighbour
  (cast neighbour ?neighbour)
  (relocate ?father (find-spot ?father [/on_floor_of (wedding-news-parlour ?rooms ?town)]))
  (initialize-minds)
  (wedding-invite ?father ?host ?house)
  (die ?daughter)
  (wedding-news-owe-news ?neighbour ?daughter ?father ?house))

; (wedding-news-lines ?neighbour ?father) - how many lines ?neighbour said to ?father that told urgent
; news.
(define-func wedding-news-lines (?neighbour ?father)
  (enter-mind ?neighbour)
  (bind (debug-to-mind ?father) ?wnl-father)
  (bind 0 ?told)
  (for-each ?line (every {@self SAY ? ?wnl-father /succ /ever})
    (if (urgent-line ?line.target)
        (then (bind (+ ?told 1) ?told))))
  (exit-mind)
  ?told)

; (wedding-news-opened ?neighbour) - ?neighbour's hail opened with the news.
(define-func wedding-news-opened (?neighbour)
  (enter-mind ?neighbour)
  (bind (substantial (any {@self SAY (formulaic opening-phrase urgent_news ?..) ? /succ /ever})) ?opened)
  (exit-mind)
  ?opened)

; (wedding-news-went ?father) - ?father, grieving his dead daughter, went to her.
(define-func wedding-news-went (?father)
  (enter-mind ?father)
  (bind @false ?went)
  (for-each ?grief (every {@self emotion [k grief] ?})
    (if (substantial (any {@self go-to ?grief.auxiliary ? /succ /ever}))
        (then (bind @true ?went) (break))))
  (exit-mind)
  ?went)

; (wedding-news-grieves ?father) - ?father grieves his daughter, knowing her dead.
(define-func wedding-news-grieves (?father)
  (enter-mind ?father)
  (bind @false ?grieves)
  (for-each ?grief (every {@self emotion [k grief] ? /ever})
    (if (substantial (any {?grief.auxiliary condition [k dead]}))
        (then (bind @true ?grieves) (break))))
  (exit-mind)
  ?grieves)

; The laws: the neighbour hailed the father with the news as its opening and said it once; the father
; grieves, left the wedding and went to her.
(define-func wedding-news-validate ()
  (cast neighbour): ?neighbour
  (cast father): ?father
  (expect (wedding-news-opened ?neighbour) "wedding-news: the neighbour's hail never opened with the news")
  (expect (= (wedding-news-lines ?neighbour ?father) 1) "wedding-news: the news was not said exactly once")
  (expect (wedding-news-grieves ?father) "wedding-news: the father does not grieve his daughter")
  (expect (> (acts ?father attend started) 0) "wedding-news: the father never attended the wedding")
  (expect (not (wedding-stayed ?father)) "wedding-news: the father never left the wedding")
  (expect (wedding-news-went ?father) "wedding-news: the father never went to his daughter"))
