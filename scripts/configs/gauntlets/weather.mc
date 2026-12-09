; The weather gauntlet's funcs (identity plan step 1c), included by weather-jump.mc and
; weather-real.mc: a thick fog lies on the town, a region. Out of doors a man sees his region's
; weather and holds it; the fog leaves a fifth of a look at a man in a lit room from out of doors, a
; fifth or less - the daylight too - at a man out of doors, and all of it between two men indoors; and
; in the presented home two lodgers who have seen it make their smalltalk on the fog, not on the sky.
; Every law holds wherever the men stand when it is judged. Seeds state only; the validate func reads.

(include "talk/talk.mc")

; The fog's strength and what it leaves of a look in the day, as LOJ tables/sight-conditions.mc
; has it.
(define-const k-weather-fog [k heavy])
(define-const k-weather-fog-sight 0.2)

; The region ?home's building stands in carries the fog.
(define-func weather-fog-over (?home)
  (spatial ?home region /env): ?region
  (check (substantial ?region))
  (set-attr ?region fog k-weather-fog))

; ?man stands in the street ?home's building stands in: out of doors.
(define-func weather-stand-outside (?man ?home)
  (spatial ?home building /env): ?house
  (spatial ?house space /env): ?street
  (check (is-a ?street [k exterior-space]))
  (relocate ?man (travel-spot ?street)))

; (weather-held ?strength) - in a mind: @self has held that his region's fog is ?strength.
(define-func weather-held (?strength)
  (bind (spatial @self region) ?region)
  (and (substantial ?region) (substantial (any {?region fog ?strength /ever}))))

; (weather-outdoors ?body) - ?body stands out of doors.
(define-func weather-outdoors (?body)
  (not (is-a (spatial ?body space /env) [k interior-space])))

; (weather-sight-law ?body) - in a mind: what the fog and the light leave of @self's look at ?body,
; where both stand now. Between two men indoors all of it; at a man in a lit room from out of doors a
; fifth; at a man out of doors a fifth or less, the daylight leaving its own share.
(define-func weather-sight-law (?body)
  (bind (sight-conditions ?body) ?left)
  (cond (case (weather-outdoors ?body) (and (> ?left 0.0) (<= ?left k-weather-fog-sight)))
        (case (weather-outdoors @self) (= ?left k-weather-fog-sight))
        (else (= ?left 1.0))))

; (weather-remarked ?speaker ?label) - in a mind: ?speaker made @self a smalltalk remark on the
; weather under ?label.
(define-func weather-remarked (?speaker ?label)
  (bind @false ?remarked)
  (for-each ?line (every {?speaker SAY (msg /smalltalk ?..) @self /past})
    (bind (nth k-msg-first-content-field ?line.target) ?said)
    (if (and (is-clause ?said) (eq ?said.label ?label))
        (then (bind @true ?remarked) (break))))
  ?remarked)

(define-func weather-startup ()
  (seed_property)
  (talk-first-home): ?home
  (make-human ?home [k lower] [k male]): ?lodger
  (setup-cast lodger ?lodger)
  (make-human ?home [k lower] [k female]): ?cook
  (setup-cast cook ?cook)
  (make-human ?home [k lower] [k male]): ?walker
  (setup-cast walker ?walker)
  (weather-fog-over ?home)
  (weather-stand-outside ?walker ?home)
  (initialize-minds)
  (talk-household ?home)
  (talk-knows-mealtimes ?lodger ?home)
  (talk-knows-mealtimes ?cook ?home)
  (spatial ?home region /env): ?region
  (talk-see-weather ?lodger ?region)
  (talk-see-weather ?cook ?region)
  (enter-mind ?lodger)
  (observe ?cook): ?weather-friend
  (debug-befriend ?weather-friend)
  (exit-mind))

(define-func weather-validate ()
  (setup-cast lodger): ?lodger
  (setup-cast cook): ?cook
  (setup-cast walker): ?walker
  ; Out of doors he saw the fog and held it. The sight law reads each body as the world holds it:
  ; the walker has never seen the cook.
  (enter-mind ?walker)
  (expect (weather-held k-weather-fog) "weather: the walker holds no fog")
  (expect (weather-sight-law ?cook) "weather: the walker's look at the cook")
  (exit-mind)
  (enter-mind ?cook)
  (expect (weather-sight-law ?walker) "weather: the cook's look at the walker")
  (expect (weather-sight-law ?lodger) "weather: the cook's look at the lodger")
  (exit-mind)
  @true)

; The real clock's laws: those above, and the presented lodgers make their smalltalk on the fog.
(define-func weather-real-validate ()
  (weather-validate)
  (setup-cast lodger): ?lodger
  (setup-cast cook): ?cook
  (enter-mind ?lodger)
  (bind (weather-remarked (debug-to-mind ?cook) fog) ?lodger-remarked)
  (exit-mind)
  (enter-mind ?cook)
  (bind (weather-remarked (debug-to-mind ?lodger) fog) ?cook-remarked)
  (exit-mind)
  (expect (or ?lodger-remarked ?cook-remarked) "weather: nobody remarked on the fog"))
