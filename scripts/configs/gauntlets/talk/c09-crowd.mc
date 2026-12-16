; c09 crowd - in each of two homes far apart, four men and one woman under one roof, the house's
; supper hour known to her and unknown to the men. The first home is presented (the bubble forms
; round the first man), the second is not. In both, every man hails her or joins the talk she is
; in, asks, and ends knowing the supper hour: a line is heard only by the participants of the talk
; it is said in. Seeds state only; the validate func reads.

(include "talk.mc")

(define-list config
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-22"
  clock real
  fps 10
  presented first
  level "Theatres/demo_tech_level_v2.grs"
  startup c09-startup)

; The household is primed - everyone under the roof knows the others and that they live there - and
; everything that would take the cast out of the house, busy them elsewhere or open a talk beside the
; one judged (getting acquainted, introductions) is inhibited: what is judged is the talk.
(define-list gauntlet validate c09-validate deadline 3
  inhibit household-table-driver want-drink-driver feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver get-acquainted-driver)

(define-func c09-startup ()
  (seed_property)
  (talk-first-home): ?home
  (make-human ?home [k lower] [k male]): ?first
  (setup-cast first ?first)
  (make-human ?home [k lower] [k male]): ?second
  (setup-cast second ?second)
  (make-human ?home [k lower] [k male]): ?third
  (setup-cast third ?third)
  (make-human ?home [k lower] [k male]): ?fourth
  (setup-cast fourth ?fourth)
  (make-human ?home [k lower] [k female]): ?cook
  (setup-cast cook ?cook)
  (talk-far-home ?home): ?far-home
  (make-human ?far-home [k lower] [k male]): ?first-u
  (setup-cast first-u ?first-u)
  (make-human ?far-home [k lower] [k male]): ?second-u
  (setup-cast second-u ?second-u)
  (make-human ?far-home [k lower] [k male]): ?third-u
  (setup-cast third-u ?third-u)
  (make-human ?far-home [k lower] [k male]): ?fourth-u
  (setup-cast fourth-u ?fourth-u)
  (make-human ?far-home [k lower] [k female]): ?cook-u
  (setup-cast cook-u ?cook-u)
  (initialize-minds)
  (talk-household ?home)
  (talk-household ?far-home)
  (talk-found-households ?home)
  (talk-found-households ?far-home)
  (talk-knows-mealtimes ?cook ?home)
  (talk-knows-mealtimes ?cook-u ?far-home))

; (c09-all-know ?a ?b ?c ?d) - all four men know the supper hour.
(define-func c09-all-know (?a ?b ?c ?d)
  (enter-mind ?a)
  (bind (knows-supper-hour) ?a-knows)
  (exit-mind)
  (enter-mind ?b)
  (bind (knows-supper-hour) ?b-knows)
  (exit-mind)
  (enter-mind ?c)
  (bind (knows-supper-hour) ?c-knows)
  (exit-mind)
  (enter-mind ?d)
  (bind (knows-supper-hour) ?d-knows)
  (exit-mind)
  (and ?a-knows ?b-knows ?c-knows ?d-knows))

(define-func c09-validate ()
  (setup-cast first): ?first
  (setup-cast second): ?second
  (setup-cast third): ?third
  (setup-cast fourth): ?fourth
  (setup-cast cook): ?cook
  (setup-cast first-u): ?first-u
  (setup-cast second-u): ?second-u
  (setup-cast third-u): ?third-u
  (setup-cast fourth-u): ?fourth-u
  (setup-cast cook-u): ?cook-u
  (expect (presented-lod ?first) "c09: the presented first man is not presented")
  (expect (unpresented-lod ?first-u) "c09: the far first man is presented")
  ; The presented crowd: the hails, and never two speaking to her at once.
  (expect (> (+ (acts ?first hail started) (acts ?second hail started) (acts ?third hail started)
                (acts ?fourth hail started))
             2)
          "c09: fewer than three men hailed her")
  (enter-mind ?cook)
  (bind (talked-with (debug-to-mind ?first)) ?talked-with-first)
  (bind (talked-with (debug-to-mind ?second)) ?talked-with-second)
  (bind (talked-with (debug-to-mind ?third)) ?talked-with-third)
  (bind (talked-with (debug-to-mind ?fourth)) ?talked-with-fourth)
  (expect (= (spoken-over) 0) "c09: two men spoke to her at once")
  (exit-mind)
  (expect (> (+ (flip ?talked-with-first 1 0) (flip ?talked-with-second 1 0)
                (flip ?talked-with-third 1 0) (flip ?talked-with-fourth 1 0))
             0)
          "c09: she talked with no man")
  (expect (c09-all-know ?first ?second ?third ?fourth) "c09: a man does not know the supper hour")
  ; The unpresented crowd: the same hails on the boards, no lines of them, the same knowledge.
  (expect (> (+ (acts ?first-u hail started) (acts ?second-u hail started) (acts ?third-u hail started)
                (acts ?fourth-u hail started) (acts ?cook-u hail started))
             0)
          "c09: the far crowd never hailed")
  (enter-mind ?cook-u)
  (expect (= (spoken-over) 0) "c09: two far men spoke to her at once")
  (exit-mind)
  (expect (c09-all-know ?first-u ?second-u ?third-u ?fourth-u) "c09: a far man does not know the supper hour"))

; (took-in ?hailer) - in a mind: @self answered a hail ?hailer made to her by taking him in -
; taking his talk up, or answering it inside her own talk, which a hailer joins before he opens.
(define-func took-in (?hailer)
  (bind (substantial (any {@self take-up ?hailer /succ /ever})) ?took)
  (for-each ?opening (every {?hailer SAY (formulaic [k opening-phrase] ?..) @self /past})
    (if (replied-by-me ?opening)
        (then (bind @true ?took) (break))))
  ?took)

; (talked-with ?hailer) - in a mind: @self came to talk with ?hailer, whose hail she turned down or
; took in: she took him in, or he took up the hail she owed him back.
(define-func talked-with (?hailer)
  (or (took-in ?hailer) (substantial (any {@self hail ?hailer /succ /ever}))))
