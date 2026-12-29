; c14 busy - in each of two homes far apart, a hungry cook who keeps the house's meal hours and knows
; her larder, and a lodger who has eaten and wonders what she wants of life. Breakfast is on as he
; seeks her out: she is about her meal, and turns his hail down or breaks their talk off naming it.
; Either way the two are left the same: he holds her busy and does not hail her again while he
; holds it, and she owes him a hail of her own, which she makes once her meal is done; then he asks
; and she answers, a reply that never ends a meal. The first home is presented (the bubble forms round
; the cook); the second is not. Seeds state only; the validate func reads.

(include "talk.mc")

(define-list config
  seeds 4242
  start "1700-01-19-06"
  end "1700-01-19-10"
  clock real
  fps 10
  presented cook
  level "Theatres/demo_tech_level_v2.gr-scene"
  startup c14-startup)

; The household is primed - everyone under the roof knows the others, that they live there and its
; meal hours - and everything that would take the cast out of the house, busy them elsewhere or open a
; talk beside the one judged (getting acquainted) is inhibited - the job search her seeded life-aim
; would send her on to the church's board among them - and the household's table too, so the lodger
; does not sit at it beside her: what is judged is the busy cook.
(define-list gauntlet validate c14-validate deadline 3
  inhibit household-table-driver want-drink-driver feel-charitable-driver want-worship-driver want-eat-out-pub-driver
          want-eat-out-restaurant-driver want-provisions-driver gamble-urge-driver
          bored-gamble-driver plan-occasion-driver plan-impromptu-supper-driver
          want-attend-guest-driver want-read-mail-driver want-putter-driver get-acquainted-driver
          want-work)

; How hungry the cook rises: past any meal's eligibility.
(define-const k-c14-hunger 0.8)

; The portions in her larder.
(define-const k-c14-larder 8)

; (c14-household ?home ?cook ?lodger) - the two under ?home's roof know each other and its meal hours;
; she is hungry and has seen the larder she keeps in its kitchen, he has eaten and wonders what she
; wants of life.
(define-func c14-household (?home ?cook ?lodger)
  (talk-household ?home)
  (found-household ?cook)
  (found-household ?lodger)
  (talk-knows-mealtimes ?cook ?home)
  (talk-knows-mealtimes ?lodger ?home)
  (set-attr ?cook hunger k-c14-hunger)
  (set-attr ?lodger hunger 0.0)
  (spatial ?home room kitchen /env): ?kitchen
  (create-entity pile ?kitchen): ?larder
  (set-attr ?larder content-kind food)
  (set-attr ?larder count k-c14-larder)
  (set-attr ?larder dish (table-sample-weighted food-particulars particular draw))
  (enter-mind ?cook)
  (observe ?larder)
  (exit-mind)
  (talk-wonder-life-aim ?lodger ?cook))

(define-func c14-startup ()
  (seed-property)
  (talk-first-home): ?home
  (make-human ?home lower female): ?cook
  (setup-cast cook ?cook)
  (make-human ?home lower male): ?lodger
  (setup-cast lodger ?lodger)
  (talk-far-home ?home): ?far-home
  (make-human ?far-home lower female): ?cook-u
  (setup-cast cook-u ?cook-u)
  (make-human ?far-home lower male): ?lodger-u
  (setup-cast lodger-u ?lodger-u)
  (initialize-minds)
  (c14-household ?home ?cook ?lodger)
  (c14-household ?far-home ?cook-u ?lodger-u))

; (c14-busy-since ?cook ?lodger) - when ?cook first said ?lodger, or a talk he was in, a line naming her
; meal as her business - a refusal or an excuse - as her mind holds it; @nothing when she never did.
(define-func c14-busy-since (?cook ?lodger)
  (enter-mind ?cook)
  (bind ?his (debug-to-mind ?lodger))
  (bind ?first @nothing)
  (for-each ?line (every {@self SAY ? ? /succ /ever})
    (bind ?business (named-business ?line.target))
    (if (and (unsubstantial ?first) (is-content-relation ?business) (eq ?business.label eat)
             (or (eq ?line.auxiliary ?his) (substantial (any {?line.auxiliary participant ?his /ever}))))
        (then (bind ?first ?line))))
  (bind ?since (flip (is-belief ?first) (start-time ?first) @nothing))
  (exit-mind)
  ?since)

; (c14-paid-back ?cook ?lodger) - ?cook said her wanted word to ?lodger once her meal was done.
(define-func c14-paid-back (?cook ?lodger)
  (enter-mind ?cook)
  (bind ?his (debug-to-mind ?lodger))
  (bind ?wanted (any /most-substantial {@self SAY (formulaic wanted-word ?..) ?his /succ /ever}))
  (bind ?eat (any /most-substantial {@self eat ? ? /ever /most-recent}))
  (bind ?paid (and (is-belief ?wanted) (is-belief ?eat) (neq (end-time ?eat) @ongoing)
                   (>= (start-time ?wanted) (end-time ?eat))))
  (exit-mind)
  ?paid)

; (c14-meal-done ?cook) - when ?cook's last meal ended, as her mind holds it; @nothing while it runs or
; when she had none.
(define-func c14-meal-done (?cook)
  (enter-mind ?cook)
  (bind ?eat (any /most-substantial {@self eat ? ? /ever /most-recent}))
  (bind ?done (flip (and (is-belief ?eat) (neq (end-time ?eat) @ongoing)) (end-time ?eat) @nothing))
  (exit-mind)
  ?done)

; (c14-hailed-while-busy ?lodger ?since ?done) - how many hails ?lodger began after ?since, when the cook
; named her meal to him, and before ?done, when it was over: none, for he holds her busy and sees her at
; her meal.
(define-func c14-hailed-while-busy (?lodger ?since ?done)
  (enter-mind ?lodger)
  (bind ?hailed 0)
  (for-each ?hail (every {@self hail ? /ever})
    (if (and (> (start-time ?hail) ?since) (< (start-time ?hail) ?done))
        (then (bind ?hailed (+ ?hailed 1)))))
  (exit-mind)
  ?hailed)

; (c14-meals-ended-by-reply ?who) - how many of ?who's meals ended, short of done, while a reply he began
; over them ran.
(define-func c14-meals-ended-by-reply (?who)
  (enter-mind ?who)
  (bind ?ended 0)
  (for-each ?respond (every {@self respond ? ? /ever})
    (for-each ?eat (every {@self eat ? ? /ever})
      (if (and (< (start-time ?eat) (start-time ?respond)) (neq (end-time ?eat) @ongoing)
               (> (end-time ?eat) (start-time ?respond)) (not (succeeded ?eat))
               (or (eq (end-time ?respond) @ongoing) (<= (end-time ?eat) (end-time ?respond))))
          (then (bind ?ended (+ ?ended 1))))))
  (exit-mind)
  ?ended)

; (c14-judge ?cook ?lodger) - the laws, for the pair in one home.
(define-func c14-judge (?cook ?lodger)
  (bind ?since (c14-busy-since ?cook ?lodger))
  (expect (substantial ?since) "c14: the cook never named her meal to the lodger, refusing or leaving him")
  (bind ?done (c14-meal-done ?cook))
  (if (and (substantial ?since) (substantial ?done))
      (then (expect (= (c14-hailed-while-busy ?lodger ?since ?done) 0)
                    "c14: the lodger hailed the cook while he held her busy")))
  (expect (c14-paid-back ?cook ?lodger) "c14: the cook never hailed the lodger back once her meal was done")
  (expect (had-life-aim-answer ?lodger ?cook) "c14: the lodger never had his answer")
  (expect (= (c14-meals-ended-by-reply ?cook) 0) "c14: a reply ended the cook's meal"))

(define-func c14-validate ()
  (setup-cast cook): ?cook
  (setup-cast lodger): ?lodger
  (setup-cast cook-u): ?cook-u
  (setup-cast lodger-u): ?lodger-u
  (expect (presented-lod ?cook) "c14: the presented cook is not presented")
  (expect (unpresented-lod ?cook-u) "c14: the far cook is presented")
  (c14-judge ?cook ?lodger)
  (c14-judge ?cook-u ?lodger-u))
