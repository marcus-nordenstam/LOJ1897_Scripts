; The lamplighter (Merlin docs/plans/crime_report_plan.md): Elias Pirouet, a lamplighter, came up Bond
; Street a quarter of an hour ago to light Cooper's Passage, saw a man come out of it far up the street
; and go off toward Tanner's Row, then went into the passage and came on a dead man lying near the old
; warehouse. Who the dead man is to him is the setup's: a stranger, Walter Pike his acquaintance, or
; Walter Pike whom he takes the player to know too. Only the setup knows the scene; every line he says
; of it is drawn by the corpus's general rules from what is implanted here. Each setup has a -player
; twin that stands him by the tree on Bond Street with the player, a detective as he has told him,
; beside him.

(define-const k-lamplighter-walk-began-min 15)

(define-const k-lamplighter-walk-ended-min 10)

(define-const k-lamplighter-entered-min 10.5)

(define-const k-lamplighter-lit-min 9)

(define-const k-lamplighter-sighting-min 13)

(define-const k-lamplighter-turned-min 12.5)

(define-const k-lamplighter-man-gone-min 12)

(define-const k-lamplighter-found-min 8)

; (lamplighter-minutes-ago ?minutes) - the instant ?minutes before now.
(define-func lamplighter-minutes-ago (?minutes)
  (- (time seconds) (seconds ?minutes min)))

; How lame the killer's leg is: past k-limping-lameness, so he limps as Elias saw him.
(define-const k-lamplighter-killer-lameness 0.5)

; How many of the killer's prints the pickaxe carries.
(define-const k-lamplighter-killer-prints 3)

; (lamplighter-days-ago ?days) - the instant ?days before now.
(define-func lamplighter-days-ago (?days)
  (- (time seconds) (seconds ?days d)))

; How far off the passage's middle the threat and the bristle may lie, the pickaxe and the body taking its middle.
(define-const k-lamplighter-litter-off-m 1.0)

; What the killer demanded of his victim, in coins, and how long before the night he wrote it.
(define-const k-lamplighter-threat-coins 20)
(define-const k-lamplighter-threat-written-days 3)

; How long ago the killer wrote the letter to his former fiancee that he never sent.
(define-const k-lamplighter-unsent-written-days 12)

; How long ago the killer and his fiancee were engaged, and how long ago she broke it off.
(define-const k-lamplighter-engaged-days 500)
(define-const k-lamplighter-jilted-days 150)

; (lamplighter-killer) - the man Elias saw come out of the passage, who killed there with the pickaxe:
; Edwin Bowden, a real townsman, tall and limping as Elias saw him, at home in (lamplighter-killer-home).
; Elias's memory of him stays the stranger he glimpsed in the dim light.
(define-func lamplighter-killer ()
  (setup-cast killer (make-named-human (lamplighter-killer-home) [k male] [n Edwin Bowden]))
  (set-attr (setup-cast killer) height [k tall])
  (set-attr (setup-cast killer) lameness k-lamplighter-killer-lameness)
  (derive-gait (setup-cast killer)))

; (lamplighter-victim) - the man killed in the passage: a real townsman, at home in
; (lamplighter-victim-home), whom (lamplighter-dead) lays there dead.
(define-func lamplighter-victim ()
  (setup-cast victim (make-human (lamplighter-victim-home) [k lower] [k male])))

; (lamplighter-former-fiancee) - the woman the killer was engaged to until she broke it off, at home in
; (lamplighter-former-fiancee-home).
(define-func lamplighter-former-fiancee ()
  (setup-cast former-fiancee (make-human (lamplighter-former-fiancee-home) [k lower] [k female])))

; (lamplighter-pig-farmer) - the killer keeps pigs for his living, and knows it.
(define-func lamplighter-pig-farmer ()
  (enter-mind (setup-cast killer))
  (begin-belief {@self job (o /invent [k pig-farmer])})
  (exit-mind))

; (lamplighter-engagement ?who ?other) - in ?who's mind, ?who and ?other became engaged, and ?who knows ?other
; by name; the bond.
(define-func lamplighter-engagement (?who ?other)
  (observe /omniscient ?other): ?le-other
  (begin-belief {?le-other name (attr ?other name)})
  (setup-as-of (lamplighter-days-ago k-lamplighter-engaged-days)
    (seat-bond fiancee ?le-other)))

; (lamplighter-jilted) - the killer and his fiancee were engaged until she broke it off, for she could not
; stand his pigs: her bond to him ended with it, while his to her holds on, as a jilted man's does
; (drivers/jilt-driver.mc). Each knows the other by name, and she knows where he lives and that he keeps pigs.
(define-func lamplighter-jilted ()
  (setup-cast killer): ?lj-killer
  (setup-cast former-fiancee): ?lj-her
  (enter-mind ?lj-killer)
  (lamplighter-engagement ?lj-killer ?lj-her)
  (exit-mind)
  (enter-mind ?lj-her)
  (lamplighter-engagement ?lj-her ?lj-killer): ?lj-bond
  (observe /omniscient ?lj-killer): ?lj-him
  (observe (lamplighter-killer-home)): ?lj-his-home
  (begin-belief {?lj-him home ?lj-his-home})
  (begin-belief {?lj-him job (o /invent [k pig-farmer])})
  (setup-as-of (lamplighter-days-ago k-lamplighter-jilted-days)
    (setup-implant-act {@self break-off ?lj-him} (lamplighter-days-ago k-lamplighter-jilted-days) /succ)
    (end-belief ?lj-bond))
  (exit-mind))

; (lamplighter-wrote ?writer ?letter ?written) - ?writer remembers writing ?letter at ?written.
(define-func lamplighter-wrote (?writer ?letter ?written)
  (enter-mind ?writer)
  (observe /omniscient ?letter): ?lw-letter
  (setup-as-of ?written
    (setup-implant-act {@self WRITE ?lw-letter} ?written /succ))
  (exit-mind))

; (lamplighter-letter ?kind ?spot ?writer ?said ?written) - a letter of ?kind lying at ?spot, ?said written on it in
; ?writer's hand at ?written and addressed as ?said's riders give; he remembers writing it. The letter.
(define-func lamplighter-letter (?kind ?spot ?writer ?said ?written)
  (create-entity ?kind ?spot): ?ll-letter
  (set-writing ?ll-letter (pen-by ?writer ?said (date ?written)))
  (tolerate (msg-rider ?said addressee)): ?ll-to
  (if (substantial ?ll-to) (then (set-attr ?ll-letter addressee ?ll-to)))
  (lamplighter-wrote ?writer ?ll-letter ?written)
  ?ll-letter)

; (lamplighter-desk-spot ?kind ?home) - where a thing of ?kind is left lying in ?home: on a table of it, else on
; the floor of the room he stands in at home.
(define-func lamplighter-desk-spot (?kind ?home)
  (bind @nothing ?lds-table)
  (for-each ?lds-room (spatial ?home rooms /env)
    (for-each ?lds-each (spatial ?lds-room contents [k table] /env)
      (if (unsubstantial ?lds-table) (then (bind ?lds-each ?lds-table)))))
  (cond (case (substantial ?lds-table) (find-spot ?kind [/on_top_of ?lds-table]))
        (else (find-spot ?kind [/on_floor_of (stand-room ?home @nothing)]))))

; (lamplighter-unsent-letter) - the letter the killer wrote his former fiancee and never sent, lying in his home:
; "Dear <her>, I still miss you.", signed with his name.
(define-func lamplighter-unsent-letter ()
  (setup-cast killer): ?lu-killer
  (attr (setup-cast former-fiancee) name): ?lu-to
  (attr ?lu-killer name): ?lu-from
  (msg /written {@i /pres emotion [k pining] @you} [/addressee ?lu-to /author ?lu-from]): ?lu-said
  (lamplighter-letter [k letter] (lamplighter-desk-spot [k letter] (lamplighter-killer-home)) ?lu-killer ?lu-said
                      (lamplighter-days-ago k-lamplighter-unsent-written-days)))

; (lamplighter-threat ?passage ?lamp) - the unsigned, unaddressed letter the killer wrote his victim, lying in ?passage
; on the ground of its lamp ?lamp beside the dead man: he will kill him unless he pays him by the night he dies.
(define-func lamplighter-threat (?passage ?lamp)
  (lamplighter-days-ago k-lamplighter-threat-written-days): ?lth-written
  (day-interval (time seconds)): ?lth-due
  (msg /written {@i terms @you (consequence -{@you pay @i <a-coin-pile k-lamplighter-threat-coins> /succ
                                                      /during (between ?lth-written ?lth-due)}
                                            {@i kill @you} ?lth-due)}): ?lth-said
  (lamplighter-letter [k threat-letter]
                      (find-spot [k threat-letter] [/on_floor_of (spatial ?lamp space /env)]
                                 [/near (setup-cast victim)] [/around ?passage] [/min_m 0.0]
                                 [/max_m k-lamplighter-litter-off-m])
                      (setup-cast killer) ?lth-said ?lth-written))

; (lamplighter-bristle ?passage ?lamp) - a bristle off the killer's pigs, lying in ?passage on the ground of its lamp
; ?lamp, beside the dead man.
(define-func lamplighter-bristle (?passage ?lamp)
  (create-entity [k pig-bristle] (find-spot [k pig-bristle] [/on_floor_of (spatial ?lamp space /env)]
                                            [/near (setup-cast victim)] [/around ?passage] [/min_m 0.0]
                                            [/max_m k-lamplighter-litter-off-m])))

; (lamplighter-printed) - the police have the prints of every man in the scene under his own name, the man Elias
; saw come out of the passage among them.
(define-func lamplighter-printed ()
  (set-attr (setup-cast lamplighter) printed-at (time seconds))
  (set-attr (setup-cast killer) printed-at (time seconds))
  (set-attr (setup-cast victim) printed-at (time seconds)))

; (lamplighter-cast) - Elias Pirouet, lower class, warm and steady, in the home the world gives him
; (lamplighter-home), the killer and his victim, all printed by the police, and the killer's former fiancee:
; the killer a pig farmer, with an unsent letter to her in his home.
(define-func lamplighter-cast ()
  (setup-cast lamplighter (make-named-human (lamplighter-home) [k male] [n Elias Pirouet]))
  (setup-spawn-file (setup-cast lamplighter) "Lamplighter_3.spawn")
  (lamplighter-killer)
  (lamplighter-victim)
  (lamplighter-former-fiancee)
  (lamplighter-printed)
  (initialize-minds)
  (lamplighter-pig-farmer)
  (lamplighter-jilted)
  (lamplighter-unsent-letter)
  (set-attr (setup-cast lamplighter) compassion 0.75)
  (set-attr (setup-cast lamplighter) psychopathy 0.1)
  (set-attr (setup-cast lamplighter) machiavellianism 0.2)
  (set-attr (setup-cast lamplighter) volatility 0.5))

; How near Bond Street a thing stands to be along it.
(define-const k-lamplighter-along-street-m 4.0)

; How far off Bond Street's carriageway a man stands to be on it.
(define-const k-lamplighter-on-street-m 0.0)

; (lamplighter-way ?kind ?address) - the scene's way of ?kind at ?address.
(define-func lamplighter-way (?kind ?address)
  (bind @nothing ?lw-found)
  (for-each ?lw-way (env-entities ?kind)
    (if (eq (attr ?lw-way address) ?address) (then (bind ?lw-way ?lw-found))))
  (check (substantial ?lw-found))
  ?lw-found)

; (lamplighter-tree ?street ?passage) - the tree Elias stood by when he saw the man: of the trees along
; ?street, the furthest from ?passage.
(define-func lamplighter-tree (?street ?passage)
  (bind @nothing ?lt-tree)
  (bind 0.0 ?lt-far)
  (for-each ?lt-each (env-entities [k tree])
    (bind (distance ?lt-each ?passage) ?lt-off)
    (if (and (< (distance ?lt-each ?street) k-lamplighter-along-street-m) (> ?lt-off ?lt-far))
        (then (bind ?lt-each ?lt-tree) (bind ?lt-off ?lt-far))))
  (check (substantial ?lt-tree))
  ?lt-tree)

; (lamplighter-lamp ?passage) - the passage's lamp: the street light nearest it.
(define-func lamplighter-lamp (?passage)
  (bind @nothing ?ll-lamp)
  (bind 1000000.0 ?ll-near)
  (for-each ?ll-each (env-entities [k street-light])
    (bind (distance ?ll-each ?passage) ?ll-off)
    (if (< ?ll-off ?ll-near) (then (bind ?ll-each ?ll-lamp) (bind ?ll-off ?ll-near))))
  (check (substantial ?ll-lamp))
  ?ll-lamp)

; (lamplighter-places) - the scene's Bond Street, Cooper's Passage and Tanner's Row, the tree on Bond
; Street Elias stood by, and the passage's lamp: [street, passage, row, tree, lamp], world things.
(define-func lamplighter-places ()
  (lamplighter-way [k street] [a _ _ Bond-Street _ street]): ?lp-street
  (head (env-entities [k passage-way])): ?lp-passage
  (head (env-entities [k row-way])): ?lp-row
  [?lp-street ?lp-passage ?lp-row (lamplighter-tree ?lp-street ?lp-passage) (lamplighter-lamp ?lp-passage)])

; (lamplighter-pickaxe ?passage ?lamp) - the murder weapon, a world thing the player can examine: a
; pickaxe lying within ?passage, as near its lamp ?lamp as there is room, with the killer's prints on it.
; A way has no box or floor of its own, so the search is on the lamp's ground, banded to the passage.
(define-func lamplighter-pickaxe (?passage ?lamp)
  (create-entity [k pickaxe] (find-spot [k pickaxe] [/on_floor_of (spatial ?lamp space /env)] [/near ?lamp]
                                        [/around ?passage] [/min_m 0.0] [/max_m 0.0])): ?lp-pickaxe
  (repeat k-lamplighter-killer-prints
    (add-attr-item ?lp-pickaxe fingerprints (setup-cast killer)))
  ?lp-pickaxe)

; (lamplighter-dead ?named ?passage ?lamp) - the victim lies dead in the middle of ?passage, stabbed: Walter Pike
; when ?named holds. A way has no box or floor of its own, so the search is on the ground of its lamp ?lamp,
; banded to the passage.
(define-func lamplighter-dead (?named ?passage ?lamp)
  (setup-cast victim): ?ld-victim
  (if ?named (then (set-attr ?ld-victim name [n Walter Pike])))
  (relocate ?ld-victim (find-spot ?ld-victim [/on_floor_of (spatial ?lamp space /env)] [/near ?passage]
                                  [/around ?passage] [/min_m 0.0] [/max_m 0.0]))
  (set-attr ?ld-victim death-cause [k stabbing])
  (die ?ld-victim)
  ?ld-victim)

; (lamplighter-night ?named) - Elias's quarter of an hour, in his own mind: his walk up Bond Street to
; the passage, the man he saw come out of the dim passage - tall, and limping as far as he could tell -
; walking off toward Tanner's Row until he lost sight of him, the passage's lamp he lit, and the dead man he came on in it near the old warehouse - Walter Pike, an acquaintance he likes, when ?named holds, else a man he
; does not know. The pickaxe he saw in the dead man is the one lying in the passage (lamplighter-pickaxe).
(define-func lamplighter-night (?named)
  (lamplighter-places): ?ln-places
  (lamplighter-pickaxe (nth 1 ?ln-places) (nth 4 ?ln-places)): ?ln-weapon
  (lamplighter-dead ?named (nth 1 ?ln-places) (nth 4 ?ln-places)): ?ln-victim
  (lamplighter-threat (nth 1 ?ln-places) (nth 4 ?ln-places)): ?ln-threat
  (lamplighter-bristle (nth 1 ?ln-places) (nth 4 ?ln-places)): ?ln-bristle
  (for-each ?ln-piece [?ln-weapon ?ln-threat ?ln-bristle] (add-attr-item ?ln-victim crime-evidence ?ln-piece))
  (enter-mind (setup-cast lamplighter))
  (begin-belief {@self job (o [k lamplighter] {org (o /invent [k town-org] [n Port Christie])} {job-id 1})})
  (observe (nth 0 ?ln-places)): ?ln-bond
  (observe (nth 1 ?ln-places)): ?ln-passage
  (observe (nth 2 ?ln-places)): ?ln-row
  (observe (nth 3 ?ln-places)): ?ln-tree
  (observe (nth 4 ?ln-places)): ?ln-lamp
  (observe ?ln-weapon): ?ln-pickaxe
  (bind (o /invent [k warehouse] [a _ _ _ _ warehouse _ _ _ the old warehouse]) ?ln-warehouse)
  (observe /omniscient ?ln-victim): ?ln-dead
  (if ?named
      (then (begin-belief {?ln-dead name [n Walter Pike]})
            (begin-belief {?ln-dead job (o /invent [k clerk])})
            (seed-stance ?ln-dead like)))
  (bind (o /invent [k human]) ?ln-man)
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-sighting-min)
    (setup-seen {?ln-passage light-level [k dim]})
    (setup-seen {?ln-man gender [k male]})
    (setup-seen {?ln-man height [k tall]})
    (setup-seen {?ln-man gait [k limping] /likely}))
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-lit-min)
    (setup-implant-act {@self LIGHT ?ln-lamp /at ?ln-passage}
                       (lamplighter-minutes-ago k-lamplighter-lit-min) /succ)): ?ln-lit
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-walk-ended-min)
    (setup-implant-act {@self go-to ?ln-passage @nothing /at ?ln-bond}
                       (lamplighter-minutes-ago k-lamplighter-walk-began-min) /succ)): ?ln-going
  (add-causes ?ln-going ?ln-lit)
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-walk-ended-min)
    (setup-implant-act {@self WALK ?ln-passage /at ?ln-bond}
                       (lamplighter-minutes-ago k-lamplighter-entered-min) /succ)): ?ln-entering
  (add-causes ?ln-entering ?ln-going)
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-sighting-min)
    (setup-seen {?ln-man WALK ?ln-bond /at ?ln-passage} ?ln-tree)): ?ln-out
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-turned-min)
    (end-belief ?ln-out)
    (setup-seen {?ln-man WALK ?ln-row /at ?ln-bond} ?ln-tree)): ?ln-down
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-man-gone-min)
    (end-belief ?ln-down))
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-found-min)
    (setup-seen {?ln-dead condition [k dead]})
    (setup-seen {?ln-dead lie-in (o /invent [k blood])})
    (setup-seen {?ln-pickaxe stuck-in ?ln-dead [k back]})
    (setup-seen {?ln-dead near ?ln-warehouse})
    (setup-implant-act {@self DISCOVER ?ln-dead /at ?ln-passage}
                       (lamplighter-minutes-ago k-lamplighter-found-min) /succ))
  (exit-mind))

; (lamplighter-player-beside) - Elias stands on Bond Street by the tree and the player, a detective as
; he has already told him, beside him with his umbrella, lantern and pistol stowed about him; the player.
(define-func lamplighter-player-beside ()
  (lamplighter-places): ?lpb-places
  (relocate (setup-cast lamplighter) (find-spot (setup-cast lamplighter) [/near (nth 3 ?lpb-places)]
                                          [/around (nth 0 ?lpb-places)]
                                          [/min_m k-lamplighter-on-street-m]
                                          [/max_m k-lamplighter-on-street-m]))
  (make-player (setup-cast lamplighter) [k male]): ?lp-player
  (introduced-as (setup-cast lamplighter) ?lp-player [k detective])
  (stow-new ?lp-player [k umbrella])
  (stow-new ?lp-player [k lantern])
  (stow-new ?lp-player [k pistol])
  ?lp-player)

; (lamplighter-at-corner) - Elias stands on Bond Street at the mouth of Cooper's Passage, by its lamp.
(define-func lamplighter-at-corner ()
  (lamplighter-places): ?lac-places
  (relocate (setup-cast lamplighter) (find-spot (setup-cast lamplighter) [/near (nth 4 ?lac-places)])))

; How hard it rains on the town the night Elias finds the dead man.
(define-const k-lamplighter-rain [k medium-strength])

; (lamplighter-rain) - it rains on the region Elias's home stands in.
(define-func lamplighter-rain ()
  (spatial (setup-cast lamplighter) region /env): ?lr-region
  (check (substantial ?lr-region))
  (set-attr ?lr-region rain k-lamplighter-rain))

; (lamplighter-stranger-setup) - the dead man is nobody Elias knows.
(define-func lamplighter-stranger-setup ()
  (lamplighter-cast)
  (lamplighter-rain)
  (lamplighter-night @false))

(define-func lamplighter-stranger-player-setup ()
  (lamplighter-stranger-setup)
  (lamplighter-player-beside))

; (lamplighter-acquaintance-setup) - the dead man is Walter Pike, an acquaintance Elias likes; whether
; the player knows him Elias cannot say.
(define-func lamplighter-acquaintance-setup ()
  (lamplighter-cast)
  (lamplighter-rain)
  (lamplighter-night @true))

(define-func lamplighter-acquaintance-player-setup ()
  (lamplighter-acquaintance-setup)
  (lamplighter-player-beside))

; (lamplighter-acquaintance-corner-setup) - Walter Pike, and Elias at the corner of Bond Street and
; Cooper's Passage, the player by the tree up the street looking down it at him: Elias must go to
; him to report it.
(define-func lamplighter-acquaintance-corner-setup ()
  (lamplighter-acquaintance-setup)
  (lamplighter-player-beside): ?lac-player
  (setup-spawn-file ?lac-player "1_NewDetective.spawn")
  (lamplighter-at-corner)
  (face-toward ?lac-player (setup-cast lamplighter)))

; (lamplighter-known-player-setup) - Walter Pike, and Elias takes the player to know him: an
; acquaintance of the player's, as Elias holds it.
(define-func lamplighter-known-player-setup ()
  (lamplighter-acquaintance-setup)
  (lamplighter-player-beside): ?lk-player
  (enter-mind (setup-cast lamplighter))
  (observe ?lk-player): ?lk-seen
  (bind (any {? name [n Walter Pike]}).subject ?lk-walter)
  (begin-belief {?lk-seen acquaintance ?lk-walter})
  (exit-mind))
