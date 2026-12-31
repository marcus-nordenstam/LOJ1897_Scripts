; The deception setups: the
; dialogue world's interviewee, Wilbur Parker, and the people the deception arcs (Merlin
; docs/plans/deception_cases.md) need, cast by role. Each is a stranger to Wilbur until a script implants
; the bond and the stances its arc needs. In `deception` none lives under his roof, setting out to get
; acquainted with him before a script stands him beside Wilbur (`@as`), and his arcs' cast share the
; other home; in `deception-household` his wife and son live in his home, as the arcs of his
; marriage and his son (2 and 3) need, and the rest share the other home. The St-Revier arcs (11 to 13)
; talk to their own interviewee - the quarryman, the housekeeper, the chambermaid - with the rest of their
; casts beside them; arc 11's own people are its setup's (arcs/arc11.mc). They and the witness each live in a home of their own, since a man asked must have
; room beside him to stand another in (the landlord too, asked in arc 13); a role two arcs share
; (brother, witness, victim, landlord) is the bonds each implants.

; (deception-own-home ?skip ?not-in ?nor-in) - the unit of a bedroom in neither building, the (?skip + 1)th
; such: a man asked in his own home needs room beside him to stand another in.
(define-func deception-own-home (?skip ?not-in ?nor-in)
  (bind ?found @nothing)
  (bind ?seen 0)
  (for-each ?b (env-entities residential-building)
    (if (and (neq ?b ?not-in) (neq ?b ?nor-in))
        (then
          (for-each ?unit (spatial ?b parts residential-unit /env)
            (for-each ?room (spatial ?unit rooms /env)
              (if (eq (kind ?room) bedroom)
                  (then
                    (if (eq ?seen ?skip) (then (bind ?found ?unit)))
                    (bind ?seen (+ ?seen 1))
                    (break))))
            (if (substantial ?found) (then (break))))))
    (if (substantial ?found) (then (break))))
  (check (substantial ?found))
  ?found)

; (deception-man-apart ?skip ?his-home ?other-home ?gender ?name) - make-named-human in his own home, the
; (?skip + 1)th apart from Wilbur's and the other home's buildings.
(define-func deception-man-apart (?skip ?his-home ?other-home ?gender ?name)
  (make-named-human (deception-own-home ?skip (spatial ?his-home building /env) (spatial ?other-home building /env))
                 ?gender ?name))

(define-func deception-startup ()
  (deception-bring-up @false))

(define-func deception-household-startup ()
  (deception-bring-up @true))

; (deception-bring-up ?household) - the cast, Wilbur's wife and son in his home when ?household holds.
(define-func deception-bring-up (?household)
  (seed-property)
  (dialogue-room-in-a-home bedroom @nothing): ?bedroom
  (spatial ?bedroom unit /env): ?his-home
  (make-human ?his-home lower male): ?man
  (set-attr ?man name [n Wilbur Parker])
  (set-attr ?man birth-date (create-date 1663 7 11))
  (dialogue-nationality ?man english)
  (setup-cast interviewee ?man)
  (setup-cast bedroom ?bedroom)
  (dialogue-room-in-a-home bedroom (spatial ?his-home building /env)): ?other-bedroom
  (spatial ?other-bedroom unit /env): ?other-home
  (bind ?family-home ?other-home)
  (if ?household (then (bind ?family-home ?his-home)))
  (setup-cast wife (make-named-human ?family-home female [n Annie Parker]))
  (setup-cast son (make-named-human ?family-home male [n Ned Parker]))
  (setup-cast lover (make-named-human ?other-home female [n Rose Marsh]))
  (setup-cast friend (make-named-human ?other-home male [n Tom Hale]))
  (setup-cast victim (make-named-human ?other-home male [n Silas Brennan]))
  (setup-cast witness (deception-man-apart 0 ?his-home ?other-home female [n Ada Burton]))
  (setup-cast landlord (deception-man-apart 12 ?his-home ?other-home male [n Joseph Lane]))
  (setup-cast priest (make-named-human ?other-home male [n Matthew Carey]))
  (setup-cast neighbour (make-named-human ?other-home male [n Jack Dixon]))
  (setup-cast stranger (make-named-human ?other-home male [n Henry Marsh]))
  (setup-cast brother (deception-man-apart 4 ?his-home ?other-home male [n Pierre Le Maistre]))
  (setup-cast constable (deception-man-apart 5 ?his-home ?other-home male [n Clement Aubin]))
  (setup-cast housekeeper (deception-man-apart 6 ?his-home ?other-home female [n Emilie Renouf]))
  (setup-cast solicitor (deception-man-apart 7 ?his-home ?other-home male [n Charles Aubin]))
  (setup-cast doctor (deception-man-apart 8 ?his-home ?other-home male [n Gaspard Guille]))
  (setup-cast chambermaid (deception-man-apart 9 ?his-home ?other-home female [n Alice Le Brun]))
  (setup-cast valet (deception-man-apart 10 ?his-home ?other-home male [n Henri Duval]))
  (setup-cast guest (deception-man-apart 11 ?his-home ?other-home female [n Odette Duret]))
  (initialize-minds))

; (deception-arc11-homes) - the Hamons' home and Matthew Vautrin's, each in a building apart from Wilbur's and the
; shared home's.
(define-func deception-arc11-homes ()
  (spatial (spatial (setup-cast bedroom) unit /env) building /env): ?a11h-his
  (spatial (spatial (setup-cast friend) unit /env) building /env): ?a11h-other
  [(deception-own-home 1 ?a11h-his ?a11h-other) (deception-own-home 3 ?a11h-his ?a11h-other)])

(define-setup deception
  label "Deception: Wilbur Parker and the cast of the arcs"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make deception-startup)

(define-setup deception-household
  label "Deception: Wilbur Parker with his wife and son at home, and the cast of the arcs"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make deception-household-startup)

(define-func make-arc11 ()
  (deception-startup)
  (arc11-setup (deception-arc11-homes)))

(define-setup arc11
  label "Arc 11: the morning after Silas Hamon killed the foreman in the tool shed"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make make-arc11)

(define-func make-arc11-control ()
  (deception-startup)
  (arc11-control-setup (deception-arc11-homes)))

(define-setup arc11-control
  label "Arc 11: the same morning, with no quarrel of Matthew Vautrin's to frame"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make make-arc11-control)

(define-func make-arc11-player ()
  (deception-startup)
  (arc11-player-setup (deception-arc11-homes)))

(define-setup arc11-player
  label "Arc 11: the same morning, the player a constable stood beside Silas Hamon"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make make-arc11-player)

(define-func make-feelings-bereaved ()
  (deception-startup)
  (feelings-bereaved-setup))

(define-setup feelings-bereaved
  label "Feelings: Jack Dixon, not yet told that his brother Arthur is dead"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make make-feelings-bereaved)

(define-func make-feelings-bereaved-player ()
  (deception-startup)
  (feelings-bereaved-player-setup))

(define-setup feelings-bereaved-player
  label "Feelings: Jack Dixon, not yet told that his brother Arthur is dead - the player beside him"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make make-feelings-bereaved-player)

(define-func make-feelings-cold-killer ()
  (deception-startup)
  (feelings-cold-killer-setup))

(define-setup feelings-cold-killer
  label "Feelings: Wilbur Parker, a cold man, killed his cousin Silas Brennan last Sunday"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make make-feelings-cold-killer)

(define-func make-feelings-cold-killer-player ()
  (deception-startup)
  (feelings-cold-killer-player-setup))

(define-setup feelings-cold-killer-player
  label "Feelings: Wilbur Parker, the cold killer - the player beside him"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make make-feelings-cold-killer-player)

(define-func make-feelings-remorseful-killer ()
  (deception-startup)
  (feelings-remorseful-killer-setup))

(define-setup feelings-remorseful-killer
  label "Feelings: Wilbur Parker, a remorseful man, killed his cousin Silas Brennan last Sunday"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make make-feelings-remorseful-killer)

(define-func make-feelings-remorseful-killer-player ()
  (deception-startup)
  (feelings-remorseful-killer-player-setup))

(define-setup feelings-remorseful-killer-player
  label "Feelings: Wilbur Parker, the remorseful killer - the player beside him"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make make-feelings-remorseful-killer-player)

(define-func make-feelings-dislikes-you-player ()
  (deception-startup)
  (feelings-dislikes-you-player-setup))

(define-setup feelings-dislikes-you-player
  label "Feelings: Henry Marsh, a stranger who dislikes and distrusts the player - the player beside him"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make make-feelings-dislikes-you-player)

(define-func make-feelings-found-dead ()
  (deception-startup)
  (feelings-found-dead-setup))

(define-setup feelings-found-dead
  label "Feelings: Jack Dixon found Abel Martin, an acquaintance, dead ten minutes ago"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make make-feelings-found-dead)

(define-func make-feelings-found-dead-player ()
  (deception-startup)
  (feelings-found-dead-player-setup))

(define-setup feelings-found-dead-player
  label "Feelings: Jack Dixon found Abel Martin dead ten minutes ago - the player beside him"
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-24-15"
  presented interviewee
  inhibit errands quiet-house
  make make-feelings-found-dead-player)
