; c12 flirt - in each of two homes far apart, a man, a woman and a lodger under one roof, the man and
; the woman unmarried. He fancies her and counts her a friend; she does not count him one. The first
; home is presented (the bubble forms round its suitor); the second is not, and its talk's protocol
; is held on the boards with no lines of it. In both he comes to be in a talk with her, whichever of
; them opens it, pays her his compliment in it, and she answers it as her motives choose; his flirt
; tells her - and the lodger, when he sees it - that he likely fancies her. Seeds state only; the
; validate func reads.

(include "talk.mc")

(define-list config
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-22"
  clock real
  fps 10
  presented suitor
  level "Theatres/demo_tech_level_v2.grs"
  startup c12-startup)

; The households are primed - everyone under a roof knows the others, that they live there and its
; meal hours, so no hail is sought to set or ask them - and
; everything that would take the cast out of the house, busy them elsewhere or open a talk beside the
; one judged (getting acquainted) is inhibited: what is judged is the courtship.
(define-list gauntlet validate c12-validate deadline 3
  inhibit want-drink-driver feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver get-acquainted-driver)

; (c12-court ?suitor ?beloved) - ?suitor counts ?beloved a friend and fancies her.
(define-func c12-court (?suitor ?beloved)
  (enter-mind ?suitor)
  (observe ?beloved): ?c12-beloved
  (debug-befriend ?c12-beloved)
  (feel-stance ?c12-beloved [k attraction] 2.5)
  (exit-mind))

(define-func c12-startup ()
  (seed_property)
  (talk-first-home): ?home
  (talk-far-home ?home): ?far-home
  (make-human ?home [k lower] [k male]): ?suitor
  (setup-cast suitor ?suitor)
  (make-human ?home [k lower] [k female]): ?beloved
  (setup-cast beloved ?beloved)
  (make-human ?home [k lower] [k male]): ?lodger
  (setup-cast lodger ?lodger)
  (make-human ?far-home [k lower] [k male]): ?suitor-u
  (setup-cast suitor-u ?suitor-u)
  (make-human ?far-home [k lower] [k female]): ?beloved-u
  (setup-cast beloved-u ?beloved-u)
  (make-human ?far-home [k lower] [k male]): ?lodger-u
  (setup-cast lodger-u ?lodger-u)
  (initialize-minds)
  (talk-household ?home)
  (talk-household ?far-home)
  (talk-knows-mealtimes ?suitor ?home)
  (talk-knows-mealtimes ?beloved ?home)
  (talk-knows-mealtimes ?lodger ?home)
  (talk-knows-mealtimes ?suitor-u ?far-home)
  (talk-knows-mealtimes ?beloved-u ?far-home)
  (talk-knows-mealtimes ?lodger-u ?far-home)
  (c12-court ?suitor ?beloved)
  (c12-court ?suitor-u ?beloved-u))

; (c12-takes-to-fancy ?suitor ?beloved) - in a mind: it saw ?suitor flirt with ?beloved and so takes
; him to likely fancy her.
(define-func c12-takes-to-fancy (?suitor ?beloved)
  (and (substantial (any {?suitor flirt ?beloved /ever}))
       (substantial (any {?suitor fancy ?beloved /likely}))))

; (c12-saw-flirt ?suitor ?beloved) - in a mind: it saw ?suitor flirt with ?beloved.
(define-func c12-saw-flirt (?suitor ?beloved)
  (substantial (any {?suitor flirt ?beloved /ever})))

(define-func c12-validate ()
  (setup-cast suitor): ?suitor
  (setup-cast beloved): ?beloved
  (setup-cast lodger): ?lodger
  (setup-cast suitor-u): ?suitor-u
  (setup-cast beloved-u): ?beloved-u
  (setup-cast lodger-u): ?lodger-u
  (expect (presented-lod ?suitor) "c12: the presented suitor is not presented")
  (expect (unpresented-lod ?suitor-u) "c12: the far suitor is presented")
  ; The presented courtship: its decorum, then what she came to know.
  (enter-mind ?suitor)
  (bind (debug-to-mind ?beloved) ?his-beloved)
  (expect (knows-talk-with @self ?his-beloved) "c12: he never came to be in a talk with her")
  (expect (substantial (any {@self fancy|desire|crave ?})) "c12: he does not fancy her")
  (exit-mind)
  (expect (> (acts ?suitor flirt started) 0) "c12: he never flirted")
  (expect (unsubstantial (what-talk ?suitor)) "c12: he is still in a talk")
  (expect (unsubstantial (what-talk ?beloved)) "c12: she is still in a talk")
  (enter-mind ?beloved)
  (bind (debug-to-mind ?suitor) ?her-suitor)
  (expect (answered-flirt ?her-suitor) "c12: she never answered his flirt")
  (expect (c12-takes-to-fancy ?her-suitor @self) "c12: she does not take him to fancy her")
  (exit-mind)
  (enter-mind ?lodger)
  (bind (debug-to-mind ?suitor) ?lodgers-suitor)
  (bind (debug-to-mind ?beloved) ?lodgers-beloved)
  (expect (or (not (c12-saw-flirt ?lodgers-suitor ?lodgers-beloved)) (c12-takes-to-fancy ?lodgers-suitor ?lodgers-beloved))
          "c12: the lodger saw him flirt and does not take him to fancy her")
  (exit-mind)
  ; The unpresented courtship: the same protocol on the boards, no lines of it, the same knowledge.
  (enter-mind ?suitor-u)
  (bind (debug-to-mind ?beloved-u) ?his-far-beloved)
  (expect (knows-talk-with @self ?his-far-beloved) "c12: the far suitor never came to be in a talk with her")
  (exit-mind)
  (expect (> (acts ?suitor-u flirt started) 0) "c12: the far suitor never flirted")
  (enter-mind ?beloved-u)
  (bind (debug-to-mind ?suitor-u) ?her-far-suitor)
  (expect (answered-flirt ?her-far-suitor) "c12: the far woman never answered his flirt")
  (expect (c12-takes-to-fancy ?her-far-suitor @self) "c12: the far woman does not take him to fancy her")
  (exit-mind)
  (enter-mind ?lodger-u)
  (bind (debug-to-mind ?suitor-u) ?far-lodgers-suitor)
  (bind (debug-to-mind ?beloved-u) ?far-lodgers-beloved)
  (expect (or (not (c12-saw-flirt ?far-lodgers-suitor ?far-lodgers-beloved))
              (c12-takes-to-fancy ?far-lodgers-suitor ?far-lodgers-beloved))
          "c12: the far lodger saw him flirt and does not take him to fancy her")
  (exit-mind))

; (answered-flirt ?other) - in a mind: ?other flirted with @self, and @self responded to it.
(define-func answered-flirt (?other)
  (bind @false ?answered)
  (for-each ?line (every {?other SAY (formulaic [k compliment]) @self /past})
    (if (replied-by-me ?line)
        (then (bind @true ?answered) (break))))
  ?answered)
