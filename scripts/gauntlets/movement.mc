; ----------------------------------------------------------------------------
; movement - the movement gauntlet: five men, five journeys, each raised by a driver the corpus
; already has and judged by what the run profile counted and what each man came to know. The
; funcs are written once here and included by one config per clock: movement-jump.mc (the
; windows, several seeds) and movement-real.mc (the real clock, one day, presented round the
; regular). Seeds state only - nothing here proposes (mlint gauntlet-purity). The three drinkers
; are seeded no thirst: a man who has never had a drink wants one at once (want-drink-driver reads
; the days since his last).
;
;   regular    - wanting a drink, taught his own town's pub by sight: enter-room-kind -> enter-building, out
;                of his home by its door, beside the pub, into it by its door -> DRINK. The plain
;                journey.
;   explorer   - wanting a drink, knows only his home: find-building surveys his town until its pub is
;                seen, then the regular's journey. Discovery.
;   locked-out - wanting a drink, in another town, taught its pub, whose every door is locked: the WALK
;                stops before the door, the cross fails, entering its bar-room fails, and he never drinks.
;                The world barring a believed way.
;   homebody   - worn out, stood in the street outside his home: go-to-bed takes him home,
;                through its door, into a bedroom, and he sleeps. Into an enclosure from outside.
;   commuter   - on shift all day at the town's pub, which he knows only by the address his job
;                names: no box until he sees it. The work drivers take him there, and he starts work.
; The regular carries an almanac in his hand the whole way: in his own mind its box goes with him.
;
; Every man's pub stands in his own town: a town has one pub, and a journey to another town is
; not what this gauntlet judges.
; ----------------------------------------------------------------------------

; The pub standing in ?town.
(define-func movement-town-pub (?town)
  (bind ?pub @nothing)
  (for-each ?candidate (env-entities pub-building)
    (if (eq (spatial ?candidate space /env) ?town)
        (then (bind ?pub ?candidate) (break))))
  (check (substantial ?pub))
  ?pub)

; A town with a pub other than ?town.
(define-func movement-other-pub-town (?town)
  (bind ?other @nothing)
  (for-each ?pub (env-entities pub-building)
    (spatial ?pub space /env): ?pub-town
    (if (not (eq ?pub-town ?town))
        (then (bind ?other ?pub-town) (break))))
  (check (substantial ?other))
  ?other)

(define-func movement-lock-doors (?building)
  (for-each ?door (spatial ?building exits /env)
    (set-attr ?door lock-status locked)))

; He holds a job, on shift all day every day, at an org whose workplace is ?premises's address: the
; premises is in his mind by that address alone.
(define-func movement-employ-at-address (?man ?premises)
  (attr ?premises address): ?address
  (enter-mind ?man)
  (o org [n Movement Works]): ?org
  (begin-belief {?org name [n Movement Works]})
  (begin-belief {?org workplace ?address})
  (o job {org ?org}): ?job
  (begin-belief {?job org ?org})
  (begin-belief {@self job ?job})
  (begin-belief {?job working-hours (weekly [sunday monday tuesday wednesday thursday friday saturday] #6:00 #22:00)})
  (exit-mind))

(define-func movement-startup ()
  (seed-property)
  (spatial (head (env-entities pub-building)) space /env): ?town
  (movement-other-pub-town ?town): ?locked-town

  (movement-nth-home ?town 0): ?regular-home
  (make-human ?regular-home lower male): ?regular
  (setup-cast regular ?regular)
  (movement-teach ?regular (movement-town-pub ?town))
  (movement-hand-book ?regular)

  (movement-nth-home ?town 1): ?explorer-home
  (make-human ?explorer-home lower male): ?explorer
  (setup-cast explorer ?explorer)

  (movement-nth-home ?locked-town 0): ?locked-out-home
  (make-human ?locked-out-home lower male): ?locked-out
  (setup-cast locked-out ?locked-out)
  (movement-town-pub ?locked-town): ?locked-pub
  (movement-teach ?locked-out ?locked-pub)
  (movement-lock-doors ?locked-pub)

  (movement-nth-home ?town 2): ?homebody-home
  (make-human ?homebody-home lower male): ?homebody
  (setup-cast homebody ?homebody)
  (set-attr ?homebody fatigue k-fatigue-max)
  (spatial ?homebody-home building /env): ?homebody-house
  (spatial ?homebody-house space /env): ?street
  (check (is-a ?street exterior-space))
  (relocate ?homebody (travel-spot ?street))

  (movement-nth-home ?town 3): ?commuter-home
  (make-human ?commuter-home lower male): ?commuter
  (setup-cast commuter ?commuter)
  (setup-cast workplace (movement-town-pub ?town))
  (movement-employ-at-address ?commuter (movement-town-pub ?town))

  (initialize-minds))

(define-func movement-validate ()
  (setup-cast regular): ?regular
  (expect (> (acts ?regular go-to succ) 0) "regular: no go-to succeeded")
  (expect (> (acts ?regular WALK succ) 1) "regular: fewer than two walks")
  (expect (> (acts ?regular DRINK succ) 0) "regular: never drank")

  (setup-cast explorer): ?explorer
  (expect (> (acts ?explorer find-building succ) 0) "explorer: never found a pub")
  (expect (> (acts ?explorer DRINK succ) 0) "explorer: never drank")

  (setup-cast locked-out): ?locked-out
  (expect (> (acts ?locked-out cross fail) 0) "locked-out: no cross failed at the locked door")
  (expect (> (acts ?locked-out enter-room-kind fail) 0) "locked-out: entering the locked pub never failed")
  (expect (= (acts ?locked-out DRINK succ) 0) "locked-out: drank in a town whose only pub is locked")

  (setup-cast homebody): ?homebody
  (expect (> (acts ?homebody enter-room succ) 0) "homebody: never entered a room of his home")
  (expect (> (acts ?homebody cross succ) 0) "homebody: never came in through a door")
  (expect (> (acts ?homebody SLEEP started) 0) "homebody: never slept")

  (enter-mind ?regular)
  (expect (< (distance (movement-right-hand-holds @self) @self) 1.0)
          "regular: the almanac in his hand stayed behind in his mind when he walked")
  (exit-mind)

  (setup-cast commuter): ?commuter
  (expect (> (acts ?commuter work started) 0) "commuter: never started work at the workplace he knew by its address")
  (attr (setup-cast workplace) address): ?workplace-address
  (enter-mind ?commuter)
  (expect (substantial (seen-premises-at ?workplace-address))
          "commuter: never saw the premises at his workplace's address")
  (exit-mind)

  (if (real-clock)
      (then (expect (presented-lod ?regular) "regular: not presented under the real clock"))))

; Every errand but the journeys judged is inhibited - the want of a drink, fatigue and work move these
; men - and idle-go-home too, so it is go-to-bed that takes the homebody home.
(define-setup movement
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  presented regular
  inhibit errands idle-go-home-driver want-work
  make movement-startup)
