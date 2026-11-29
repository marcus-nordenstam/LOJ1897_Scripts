; c02 three - in each of two homes far apart, two men and one woman under one roof, the house's
; supper hour known to her and unknown to the men. The first home is presented (the bubble forms
; round the first man): each man hails her to ask it, at once; she takes one up and answers him in
; that talk, and the other, standing by, hears the answer. The second home is not presented: there
; is no hail and no talk, each man asks her straight out. In both, the men end knowing the supper
; hour and never two speak to her at once. The first man also asks her what she wants her life to
; amount to, which she tells only a friend: she answers that it is none of his business, and he
; takes her to withhold it from him. Seeds state only; the validate func reads.

(include "talk.mc")

(define-list config
  seeds 4242
  start 1700-01-19-06
  end 1700-01-19-22
  clock real
  fps 10
  presented first
  level "Theatres/demo_tech_level_v2.grs"
  startup c02-startup)

; The household is primed - everyone under the roof knows the others and that they live there - and
; everything that would take the cast out of the house, busy them elsewhere or open a talk beside the
; one judged (getting acquainted, introductions) is inhibited: what is judged is the talk. A man in a
; talk hails nobody from inside it, so a talk the men open between themselves first keeps them from her.
(define-list gauntlet validate c02-validate deadline 3
  inhibit household-table-driver want-drink-driver feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver get-acquainted-driver
          introduce-driver)

(define-func c02-startup ()
  (seed_property)
  (talk-first-home): ?home
  (make-human ?home [k lower] [k male]): ?first
  (cast first ?first)
  (make-human ?home [k lower] [k male]): ?second
  (cast second ?second)
  (make-human ?home [k lower] [k female]): ?cook
  (cast cook ?cook)
  (talk-far-home ?home): ?far-home
  (make-human ?far-home [k lower] [k male]): ?first-u
  (cast first-u ?first-u)
  (make-human ?far-home [k lower] [k male]): ?second-u
  (cast second-u ?second-u)
  (make-human ?far-home [k lower] [k female]): ?cook-u
  (cast cook-u ?cook-u)
  (initialize-minds)
  (talk-household ?home)
  (talk-household ?far-home)
  (talk-found-households ?home)
  (talk-found-households ?far-home)
  (talk-knows-mealtimes ?cook ?home)
  (talk-knows-mealtimes ?cook-u ?far-home)
  (talk-wonder-life-aim ?first ?cook)
  (talk-wonder-life-aim ?first-u ?cook-u))

(define-func c02-validate ()
  (cast first): ?first
  (cast second): ?second
  (cast cook): ?cook
  (cast first-u): ?first-u
  (cast second-u): ?second-u
  (cast cook-u): ?cook-u
  (expect (presented-lod ?first) "c02: the presented first man is not presented")
  (expect (unpresented-lod ?first-u) "c02: the far first man is presented")
  ; The presented three: a talk she was hailed into, then what the men came to know.
  (enter-mind ?first)
  (bind (debug-to-mind ?cook) ?firsts-cook)
  (bind (substantial (any {@self take-up ?firsts-cook /succ /ever})) ?first-took-her-up)
  (expect (knows-supper-hour) "c02: the first does not know the supper hour")
  (expect (withheld-from-me ?firsts-cook) "c02: she told him what she tells only a friend, or he never learned she would not")
  (exit-mind)
  (enter-mind ?second)
  (bind (debug-to-mind ?cook) ?seconds-cook)
  (bind (substantial (any {@self take-up ?seconds-cook /succ /ever})) ?second-took-her-up)
  (expect (knows-supper-hour) "c02: the second does not know the supper hour")
  (exit-mind)
  (expect (or (> (acts ?cook take-up succ) 0) ?first-took-her-up ?second-took-her-up)
          "c02: no hail between her and a man was taken up")
  (enter-mind ?cook)
  (expect (substantial (any {? participant @self /ever})) "c02: she knows no talk she was in")
  (expect (= (spoken-over) 0) "c02: two men spoke to her at once")
  (exit-mind)
  (expect (unsubstantial (what-talk ?cook)) "c02: she is still in a talk")
  ; The unpresented three: the same protocol on the boards, no lines of it, the same knowledge.
  (expect (> (+ (acts ?first-u hail started) (acts ?second-u hail started) (acts ?cook-u hail started)) 0)
          "c02: the far three never hailed")
  (enter-mind ?cook-u)
  (expect (= (spoken-over) 0) "c02: two far men spoke to her at once")
  (exit-mind)
  (enter-mind ?first-u)
  (expect (knows-supper-hour) "c02: the far first does not know the supper hour")
  (expect (withheld-from-me (debug-to-mind ?cook-u)) "c02: the far cook told him what she tells only a friend, or he never learned she would not")
  (exit-mind)
  (enter-mind ?second-u)
  (expect (knows-supper-hour) "c02: the far second does not know the supper hour")
  (exit-mind))
