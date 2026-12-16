; c11 smalltalk - in each of two homes far apart, two lodgers under one roof who have both seen the
; day's weather. He counts her a friend and seeks her company with his news - he has just got engaged
; to a woman of the other home; she does not count him
; one. The first home is presented (the bubble forms round the lodger): in that talk she is ill at
; ease and makes her remark on the weather, and he answers it - with a remark of his own or by
; agreeing. The second is not: he hails her there too and they talk, its lines never voiced, but
; unease and the smalltalk it prompts are presented only (classify-unease, smalltalk-unease-driver),
; so the far pair never makes smalltalk. Seeds state only; the validate func reads.

(include "talk.mc")

(define-list config
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-22"
  clock real
  fps 10
  presented lodger
  level "Theatres/demo_tech_level_v2.grs"
  startup c11-startup)

; The household is primed - everyone under the roof knows the others, that they live there and its
; meal hours, so no hail is sought to set or ask them - and
; everything that would take the cast out of the house, busy them elsewhere or open a talk beside the
; one judged (getting acquainted) is inhibited: what is judged is the talk.
(define-list gauntlet validate c11-validate deadline 3
  inhibit want-drink-driver feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver get-acquainted-driver)

; (c11-lodgers ?home ?lodger ?cook ?elsewhere) - the two under ?home's roof know each other and have seen
; the day's weather; he counts her a friend and has news for her, engaged to a woman of ?elsewhere.
(define-func c11-lodgers (?home ?lodger ?cook ?elsewhere)
  (talk-household ?home)
  (talk-knows-mealtimes ?lodger ?home)
  (talk-knows-mealtimes ?cook ?home)
  (spatial ?home town /env): ?town
  (talk-see-weather ?lodger ?town)
  (talk-see-weather ?cook ?town)
  (enter-mind ?lodger)
  (observe ?cook): ?c11-friend
  (debug-befriend ?c11-friend)
  (exit-mind)
  (talk-engage ?lodger ?elsewhere [k female]))

(define-func c11-startup ()
  (seed_property)
  (talk-first-home): ?home
  (make-human ?home [k lower] [k male]): ?lodger
  (setup-cast lodger ?lodger)
  (make-human ?home [k lower] [k female]): ?cook
  (setup-cast cook ?cook)
  (talk-far-home ?home): ?far-home
  (make-human ?far-home [k lower] [k male]): ?lodger-u
  (setup-cast lodger-u ?lodger-u)
  (make-human ?far-home [k lower] [k female]): ?cook-u
  (setup-cast cook-u ?cook-u)
  (initialize-minds)
  (c11-lodgers ?home ?lodger ?cook ?far-home)
  (c11-lodgers ?far-home ?lodger-u ?cook-u ?home))

(define-func c11-validate ()
  (setup-cast lodger): ?lodger
  (setup-cast cook): ?cook
  (setup-cast lodger-u): ?lodger-u
  (setup-cast cook-u): ?cook-u
  (expect (presented-lod ?lodger) "c11: the presented lodger is not presented")
  (expect (unpresented-lod ?lodger-u) "c11: the far lodger is presented")
  ; The presented pair: the talk, her unease in it, the smalltalk it asks for.
  (expect (> (acts ?lodger hail succ) 0) "c11: he never sought her company")
  (expect (> (+ (acts ?lodger smalltalk started) (acts ?cook smalltalk started)) 0) "c11: nobody made smalltalk")
  (enter-mind ?lodger)
  (bind (answered-smalltalk (debug-to-mind ?cook)) ?lodger-answered)
  (exit-mind)
  (enter-mind ?cook)
  (bind (answered-smalltalk (debug-to-mind ?lodger)) ?cook-answered)
  (expect (unsubstantial (any {@self unease ?})) "c11: she is still ill at ease")
  (exit-mind)
  (expect (or ?lodger-answered ?cook-answered) "c11: no remark on the weather was answered")
  (expect (unsubstantial (what-talk ?lodger)) "c11: he is still in a talk")
  (expect (unsubstantial (what-talk ?cook)) "c11: she is still in a talk")
  ; The unpresented pair: the same hail on the boards, no lines of it, and no smalltalk.
  (expect (> (+ (acts ?lodger-u hail started) (acts ?cook-u hail started)) 0) "c11: the far pair never hailed")
  (expect (= (+ (acts ?lodger-u smalltalk started) (acts ?cook-u smalltalk started)) 0) "c11: the far pair made smalltalk - there is none unpresented"))

; (answered-smalltalk ?other) - in a mind: ?other made a smalltalk remark to @self, and @self
; responded to it.
(define-func answered-smalltalk (?other)
  (bind @false ?answered)
  (for-each ?line (every {?other SAY (msg /smalltalk ?..) @self /past})
    (if (replied-by-me ?line)
        (then (bind @true ?answered) (break))))
  ?answered)
