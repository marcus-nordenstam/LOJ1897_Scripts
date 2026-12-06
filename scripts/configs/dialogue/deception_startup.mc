; The bring-up of the deception test worlds (deception_world.mc, deception_household_world.mc): the
; dialogue world's interviewee, Wilbur Parker, and the people the deception arcs (Merlin
; docs/plans/deception_cases.md) need, cast by role. Each is a stranger to Wilbur until a script implants
; the bond and the stances its arc needs. In deception_world none lives under his roof, setting out to get
; acquainted with him before a script stands him beside Wilbur (`@as`), and his arcs' cast share the
; other home; in deception_household_world his wife and son live in his home, as the arcs of his
; marriage and his son (2 and 3) need, and the rest share the other home. The St-Revier arcs (11 to 13)
; talk to their own interviewee - the quarryman, the housekeeper, the chambermaid - with the rest of their
; casts beside them; arc 11's own people are its setup's (arcs/arc11.mc). They and the witness each live in a home of their own, since a man asked must have
; room beside him to stand another in (the landlord too, asked in arc 13); a role two arcs share
; (brother, witness, victim, landlord) is the bonds each implants.

(include "dialogue_startup.mc")

; (deception-own-home ?skip ?not-in ?nor-in) - the unit of a bedroom in neither building, the (?skip + 1)th
; such: a man asked in his own home needs room beside him to stand another in.
(define-func deception-own-home (?skip ?not-in ?nor-in)
  (bind @nothing ?found)
  (bind 0 ?seen)
  (for-each ?b (env-entities [k residential-building])
    (if (and (neq ?b ?not-in) (neq ?b ?nor-in))
        (then
          (for-each ?unit (spatial ?b parts [k unit] /env)
            (for-each ?room (spatial ?unit rooms /env)
              (if (eq (kind ?room) [k bedroom])
                  (then
                    (if (eq ?seen ?skip) (then (bind ?unit ?found)))
                    (bind (+ ?seen 1) ?seen)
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
  (seed_property)
  (dialogue-room-in-a-home [k bedroom] @nothing): ?bedroom
  (spatial ?bedroom unit /env): ?his-home
  (make-human ?his-home [k lower] [k male]): ?man
  (set-attr ?man name [n Wilbur Parker])
  (set-attr ?man birth-date (create-date 1663 7 11))
  (dialogue-nationality ?man [k english])
  (cast interviewee ?man)
  (cast bedroom ?bedroom)
  (dialogue-room-in-a-home [k bedroom] (spatial ?his-home building /env)): ?other-bedroom
  (spatial ?other-bedroom unit /env): ?other-home
  (bind ?other-home ?family-home)
  (if ?household (then (bind ?his-home ?family-home)))
  (cast wife (make-named-human ?family-home [k female] [n Annie Parker]))
  (cast son (make-named-human ?family-home [k male] [n Ned Parker]))
  (cast lover (make-named-human ?other-home [k female] [n Rose Marsh]))
  (cast friend (make-named-human ?other-home [k male] [n Tom Hale]))
  (cast victim (make-named-human ?other-home [k male] [n Silas Brennan]))
  (cast witness (deception-man-apart 0 ?his-home ?other-home [k female] [n Ada Burton]))
  (cast landlord (deception-man-apart 12 ?his-home ?other-home [k male] [n Joseph Lane]))
  (cast priest (make-named-human ?other-home [k male] [n Matthew Carey]))
  (cast neighbour (make-named-human ?other-home [k male] [n Jack Dixon]))
  (cast stranger (make-named-human ?other-home [k male] [n Henry Marsh]))
  (cast brother (deception-man-apart 4 ?his-home ?other-home [k male] [n Pierre Le Maistre]))
  (cast constable (deception-man-apart 5 ?his-home ?other-home [k male] [n Clement Aubin]))
  (cast housekeeper (deception-man-apart 6 ?his-home ?other-home [k female] [n Emilie Renouf]))
  (cast solicitor (deception-man-apart 7 ?his-home ?other-home [k male] [n Charles Aubin]))
  (cast doctor (deception-man-apart 8 ?his-home ?other-home [k male] [n Gaspard Guille]))
  (cast chambermaid (deception-man-apart 9 ?his-home ?other-home [k female] [n Alice Le Brun]))
  (cast valet (deception-man-apart 10 ?his-home ?other-home [k male] [n Henri Duval]))
  (cast guest (deception-man-apart 11 ?his-home ?other-home [k female] [n Odette Duret]))
  (initialize-minds))
