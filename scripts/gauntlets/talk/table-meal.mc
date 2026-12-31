; table-meal - SITTING AT A TABLE AND EATING IS A MEAL: two men eating at one table take part in one meal,
; and a talk between them there is part of it, so it never interrupts either one's eating (EAT on his
; body, SAY on his mouth). Three tables, each with a hungry pair, one of whom wonders what the other wants
; of life:
;   household - a man and his lodger at their home's table, at the household's own meal;
;   feast     - two guests at a wedding held in a house, where its kitchen keeps food: they eat at the
;               wedding rather than going home for it, and neither leaves it;
;   pub       - two men with no food at home who buy their supper at the town's pub, eating in its
;               bar-room, a meal started within the pub's shift.
; The laws, at each table: both ate, the one had his answer, and their talk was started within the meal
; they ate; the feast's and the pub's meal was started within the wedding and the shift. The funcs are
; written once here and included by table-meal-jump.mc and table-meal-real.mc.
; A talk is started within the meal only when both men eat at it as it begins, so each pair is set up to
; be eating before anything else can draw them together: each run opens at 06:00, breakfast's hour; the
; guests stand at a table in the kitchen the feast is laid in; the diners' household keeps its supper at
; that hour and they stand at a table in the pub's bar-room; and those two pairs are no friends, so the
; question is the one thing that brings them to talk, and a hungry man eats before he asks it. The level
; holds no table a man sits at, so a dining table is set where each pair away from home eats: the meal's
; venue is that table (table-at, funcs/table-meals.mc).

(include "wedding.mc")

; How hungry each man is when the run begins: past any meal's eligibility.
(define-const k-table-meal-hunger 0.8)

; Each diner's body keeps the town's own hours: a jump window opens on the morning body a night's fast
; leaves (morning-body, funcs/physiology.mc), and only a man whose clock is not behind the town's rises
; to it hungry at breakfast's hour.
(define-const k-table-meal-chronotype 0.0)

; The portions laid in a kitchen's larder.
(define-const k-table-meal-larder 8)

; (table-meal-larder ?home) - the food pile in ?home's kitchen, laid in for the run: its own larder, else
; a new one.
(define-func table-meal-larder (?home)
  (spatial ?home room kitchen /env): ?kitchen
  (bind ?larder @nothing)
  (for-each ?pile (spatial ?kitchen contents pile /env)
    (if (attr-is ?pile content-kind food) (then (bind ?larder ?pile))))
  (if (unsubstantial ?larder)
      (then (create-entity pile ?kitchen): ?larder
            (set-attr ?larder content-kind food)
            (set-attr ?larder dish (table-sample-weighted food-particulars particular draw))))
  (set-attr ?larder count k-table-meal-larder)
  ?larder)

; (table-meal-empty-larders ?home) - every food pile in ?home's kitchen is empty.
(define-func table-meal-empty-larders (?home)
  (spatial ?home room kitchen /env): ?kitchen
  (for-each ?pile (spatial ?kitchen contents pile /env)
    (if (attr-is ?pile content-kind food) (then (set-attr ?pile count 0)))))

; (table-meal-diner ?man ?larder) - ?man is hungry and has seen ?larder.
(define-func table-meal-diner (?man ?larder)
  (set-attr ?man hunger k-table-meal-hunger)
  (set-attr ?man chronotype k-table-meal-chronotype)
  (enter-mind ?man)
  (observe ?larder)
  (exit-mind))

; (table-meal-pub-diner ?man ?pub) - ?man is hungry, carries a comfortable purse, so his supper's price
; weighs on him as on any man of means, and stands in the pub's bar-room, which he knows.
(define-func table-meal-pub-diner (?man ?pub)
  (set-attr ?man hunger k-table-meal-hunger)
  (set-attr ?man chronotype k-table-meal-chronotype)
  (set-attr (attr ?man carrying-cash-pile) count k-money-reference-balance)
  (what-bar-room ?pub): ?bar
  (relocate ?man (find-spot ?man /(on-floor-of ?bar)))
  (movement-teach ?man ?pub)
  (movement-teach ?man ?bar))

; (table-meal-guest ?man ?house) - ?man stands in ?house's kitchen.
(define-func table-meal-guest (?man ?house)
  (relocate ?man (find-spot ?man /(on-floor-of (spatial ?house room kitchen /env)))))

; (table-meal-table ?man ?other) - a dining table stands beside ?man, a part of his room, and ?other stands
; at it too.
(define-func table-meal-table (?man ?other)
  (create-entity dining-table (find-spot dining-table /(at-or-near ?man)) (spatial ?man space /env)): ?table
  (relocate ?other (find-spot ?other /(on-floor-of (spatial ?man space /env)) /(near ?table))))

; (table-meal-early-supper ?who ?home) - ?who knows his household's meals, its supper kept at the run's
; opening hour.
(define-func table-meal-early-supper (?who ?home)
  (talk-knows-mealtimes ?who ?home)
  (enter-mind ?who)
  (o /known <occasion-at supper (observe ?home)>): ?tmes-supper
  (end-belief {?tmes-supper held-on ?})
  (begin-belief {?tmes-supper held-on (weekly [sunday monday tuesday wednesday thursday friday saturday] #6:00 #7:00)})
  (exit-mind))

(define-func table-meal-startup ()
  (seed-property)
  (spatial (head (env-entities pub-building)) space /env): ?town
  (nth 0 (env-entities pub-building)): ?pub
  (movement-nth-home ?town 0): ?home
  (make-human ?home lower male): ?householder
  (setup-cast householder ?householder)
  (make-human ?home lower male): ?lodger
  (setup-cast lodger ?lodger)
  (movement-nth-home ?town 1): ?house
  (make-human ?house lower female): ?host
  (setup-cast host ?host)
  (movement-nth-home ?town 2): ?guest-home
  (make-human ?guest-home lower male): ?guest
  (setup-cast guest ?guest)
  (movement-nth-home ?town 3): ?friend-home
  (make-human ?friend-home lower male): ?friend
  (setup-cast friend ?friend)
  (movement-nth-home ?town 4): ?diner-home
  (make-human ?diner-home lower male): ?diner
  (setup-cast diner ?diner)
  (movement-nth-home ?town 5): ?neighbour-home
  (make-human ?neighbour-home lower male): ?neighbour
  (setup-cast neighbour ?neighbour)
  (table-meal-empty-larders ?diner-home)
  (table-meal-empty-larders ?neighbour-home)
  (initialize-minds)
  (talk-household ?home)
  (talk-found-households ?home)
  (talk-knows-mealtimes ?householder ?home)
  (talk-knows-mealtimes ?lodger ?home)
  (table-meal-larder ?home): ?home-larder
  (table-meal-diner ?householder ?home-larder)
  (table-meal-diner ?lodger ?home-larder)
  (talk-wonder-life-aim ?lodger ?householder)
  (table-meal-guest ?guest ?house)
  (table-meal-guest ?friend ?house)
  (table-meal-table ?guest ?friend)
  (wedding-invite ?guest ?host ?house)
  (wedding-invite ?friend ?host ?house)
  (table-meal-larder ?house): ?feast
  (table-meal-diner ?guest ?feast)
  (table-meal-diner ?friend ?feast)
  (talk-wonder-life-aim ?guest ?friend)
  (table-meal-early-supper ?diner ?diner-home)
  (table-meal-early-supper ?neighbour ?neighbour-home)
  (table-meal-pub-diner ?diner ?pub)
  (table-meal-pub-diner ?neighbour ?pub)
  (table-meal-table ?diner ?neighbour)
  (talk-wonder-life-aim ?neighbour ?diner))

; (table-meal-talk-within-meal ?man ?other) - ?man knows a talk he and ?other took part in that was
; started within a meal.
(define-func table-meal-talk-within-meal (?man ?other)
  (enter-mind ?man)
  (bind ?known (debug-to-mind ?other))
  (bind ?found @false)
  (if (is-object ?known)
      (then
        (for-each ?part (every {? participant @self /ever})
          (bind ?talk ?part.subject)
          (bind ?within (any /most-substantial {?talk occasion ?}))
          (if (and (substantial (any {?talk participant ?known /ever}))
                   (is-belief ?within) (is-a ?within.target meal))
              (then (bind ?found @true) (break))))))
  (exit-mind)
  ?found)

; (table-meal-ate ?a ?b) - ?a and ?b each ate something.
(define-func table-meal-ate (?a ?b)
  (and (> (acts ?a EAT succ) 0) (> (acts ?b EAT succ) 0)))

; (table-meal-within ?man ?kind) - ?man holds a meal at a table that was started within an activity of
; ?kind.
(define-func table-meal-within (?man ?kind)
  (enter-mind ?man)
  (bind ?found @false)
  (for-each ?within (every {? occasion ? /ever})
    (if (and (is-a ?within.subject meal) (is-a ?within.target ?kind))
        (then (bind ?found @true) (break))))
  (exit-mind)
  ?found)

; The laws: at each table both ate, the one had his answer and their talk was started within their
; meal; the guests' and the diners' meal was started within the wedding and the shift; neither guest
; left the wedding.
(define-func table-meal-validate ()
  (setup-cast householder): ?householder
  (setup-cast lodger): ?lodger
  (setup-cast guest): ?guest
  (setup-cast friend): ?friend
  (setup-cast diner): ?diner
  (setup-cast neighbour): ?neighbour
  (expect (table-meal-ate ?lodger ?householder) "table-meal household: a man never ate")
  (expect (had-life-aim-answer ?lodger ?householder) "table-meal household: the lodger never had his answer")
  (expect (table-meal-talk-within-meal ?lodger ?householder)
          "table-meal household: their talk was not started within their meal")
  (expect (table-meal-ate ?guest ?friend) "table-meal feast: a guest never ate")
  (expect (and (table-meal-within ?guest wedding) (table-meal-within ?friend wedding))
          "table-meal feast: a guest's meal was not started within the wedding")
  (expect (had-life-aim-answer ?guest ?friend) "table-meal feast: the guest never had his answer")
  (expect (table-meal-talk-within-meal ?guest ?friend)
          "table-meal feast: their talk was not started within their meal")
  (expect (and (wedding-stayed ?guest) (wedding-stayed ?friend)) "table-meal feast: a guest left the wedding")
  (expect (table-meal-ate ?neighbour ?diner) "table-meal pub: a diner never ate")
  (expect (and (table-meal-within ?neighbour shift) (table-meal-within ?diner shift))
          "table-meal pub: a diner's meal was not started within the shift")
  (expect (had-life-aim-answer ?neighbour ?diner) "table-meal pub: the neighbour never had his answer")
  (expect (table-meal-talk-within-meal ?neighbour ?diner)
          "table-meal pub: their talk was not started within their meal"))

(define-setup table-meal
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  presented guest
  inhibit feel-charitable-driver want-worship-driver plan-occasion-driver want-read-mail-driver
          want-putter-driver want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-impromptu-supper-driver idle-go-home-driver get-acquainted-driver
          want-drink-driver want-work
  make table-meal-startup)
