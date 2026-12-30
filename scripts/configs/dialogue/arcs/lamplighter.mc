; The lamplighter (Merlin docs/plans/crime_report_plan.md): Elias Pirouet, a lamplighter, came up Bond
; Street a quarter of an hour ago to light Cooper's Passage, saw a man come out of it far up the street
; and go off toward Tanner's Row, then went into the passage and came on a dead man lying near the old
; warehouse. Who the dead man is to him is the setup's: a stranger, Walter Pike his acquaintance, or
; Walter Pike whom he takes the player to know too. Only the setup knows the scene; every line he says
; of it is drawn by the corpus's general rules from what is implanted here. Each setup has a -player
; twin that stands him by the tree on Bond Street with the player, a detective as he has told him,
; beside him.

(define-const k-lamplighter-walk-began-min 15)

(define-const k-lamplighter-killed-min 14)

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
(define-const k-lamplighter-killer-height-cm 184.0)
(define-const k-lamplighter-killer-weight-kg 80.0)

; How many of the killer's prints the pickaxe carries.
(define-const k-lamplighter-killer-prints 3)

; (lamplighter-days-ago ?days) - the instant ?days before now.
(define-func lamplighter-days-ago (?days)
  (- (time seconds) (seconds ?days d)))

; How far off the passage's middle the threat and the bristle may lie, the body taking its middle.
(define-const k-lamplighter-litter-off-m 1.0)

; What the killer demanded of his victim, in coins, and how long before the night he wrote it.
(define-const k-lamplighter-threat-coins 20)
(define-const k-lamplighter-threat-written-days 3)

; How long ago the killer wrote the letter to his former fiancee that he never sent.
(define-const k-lamplighter-unsent-written-days 12)

; How long ago the killer and his fiancee were engaged, and how long ago she broke it off.
(define-const k-lamplighter-engaged-days 500)
(define-const k-lamplighter-jilted-days 150)

; How long before the night the victim lost to the killer at cards in the pub, owing him since, and how long
; the game went on.
(define-const k-lamplighter-game-days 40)
(define-const k-lamplighter-game-min 90)

; How long before the night the victim told his friend what he owed.
(define-const k-lamplighter-told-friend-days 10)

; How long before the night the victim meant to leave the island rather than pay, and how long after it his
; steamer sails.
(define-const k-lamplighter-leaving-days 2)
(define-const k-lamplighter-sailing-days 1)

; (lamplighter-days-hence ?days) - the instant ?days after now.
(define-func lamplighter-days-hence (?days)
  (+ (time seconds) (seconds ?days d)))

; (lamplighter-killer) - the man Elias saw come out of the passage, who killed there with the pickaxe:
; Edwin Bowden, a real townsman, tall and limping as Elias saw him, at home in (lamplighter-killer-home).
; Elias's memory of him stays the stranger he glimpsed in the dim light.
(define-func lamplighter-killer ()
  (setup-cast killer (make-named-human (lamplighter-killer-home) male [n Edwin Bowden]))
  (set-size (setup-cast killer) male k-lamplighter-killer-height-cm k-lamplighter-killer-weight-kg)
  (reshape (setup-cast killer) (attr (setup-cast killer) age))
  (set-attr (setup-cast killer) lameness k-lamplighter-killer-lameness)
  (derive-gait (setup-cast killer)))

; (lamplighter-victim) - the man killed in the passage: a real townsman, at home in
; (lamplighter-victim-home), whom (lamplighter-dead) lays there dead.
(define-func lamplighter-victim ()
  (setup-cast victim (make-human (lamplighter-victim-home) lower male)))

; (lamplighter-former-fiancee) - the woman the killer was engaged to until she broke it off, at home in
; (lamplighter-former-fiancee-home).
(define-func lamplighter-former-fiancee ()
  (setup-cast former-fiancee (make-human (lamplighter-former-fiancee-home) lower female)))

; (lamplighter-pig-farmer) - the killer keeps pigs for his living, and knows it.
(define-func lamplighter-pig-farmer ()
  (enter-mind (setup-cast killer))
  (begin-belief {@self job (o /invent pig-farmer)})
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
  (begin-belief {?lj-him job (o /invent pig-farmer)})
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
  (tolerate (msg-rider ?said /addressee)): ?ll-to
  (if (substantial ?ll-to) (then (set-attr ?ll-letter addressee ?ll-to)))
  (lamplighter-wrote ?writer ?ll-letter ?written)
  ?ll-letter)

; (lamplighter-desk-spot ?kind ?home) - where a thing of ?kind is left lying in ?home: on a table of it, else on
; the floor of the room he stands in at home.
(define-func lamplighter-desk-spot (?kind ?home)
  (bind ?lds-table @nothing)
  (for-each ?lds-room (spatial ?home rooms /env)
    (for-each ?lds-each (spatial ?lds-room contents table /env)
      (if (unsubstantial ?lds-table) (then (bind ?lds-table ?lds-each)))))
  (cond (case (substantial ?lds-table) (find-spot ?kind /(on-top-of ?lds-table)))
        (else (find-spot ?kind /(on-floor-of (stand-room ?home @nothing))))))

; (lamplighter-unsent-letter) - the letter the killer wrote his former fiancee and never sent, lying in his home:
; "Dear <her>, I still miss you.", signed with his name.
(define-func lamplighter-unsent-letter ()
  (setup-cast killer): ?lu-killer
  (attr (setup-cast former-fiancee) name): ?lu-to
  (attr ?lu-killer name): ?lu-from
  (msg /written {@i /pres emotion pining @you} /(addressee ?lu-to) /(author ?lu-from)): ?lu-said
  (lamplighter-letter letter (lamplighter-desk-spot letter (lamplighter-killer-home)) ?lu-killer ?lu-said
                      (lamplighter-days-ago k-lamplighter-unsent-written-days)))

; (lamplighter-threat-written) - when the killer wrote his threat.
(define-func lamplighter-threat-written ()
  (lamplighter-days-ago k-lamplighter-threat-written-days))

; (lamplighter-threat-due) - when the threat falls due: the day of the night the victim dies.
(define-func lamplighter-threat-due ()
  (day-interval (time seconds)))

; (lamplighter-threat-window) - the time the threat gave the victim to pay in.
(define-func lamplighter-threat-window ()
  (between (lamplighter-threat-written) (lamplighter-threat-due)))

; (lamplighter-threat ?passage ?lamp) - the unsigned, unaddressed letter the killer wrote his victim, lying in ?passage
; on the ground of its lamp ?lamp beside the dead man: he will kill him unless he pays him by the night he dies.
(define-func lamplighter-threat (?passage ?lamp)
  (lamplighter-threat-written): ?lth-written
  (lamplighter-threat-due): ?lth-due
  (lamplighter-threat-window): ?lth-window
  (msg /written {@i terms @you (consequence -{@you pay @i <a-coin-pile k-lamplighter-threat-coins> /succ
                                                      /(during ?lth-window)}
                                            {@i kill @you} ?lth-due)}): ?lth-said
  (lamplighter-letter threat-letter
                      (find-spot threat-letter /(on-floor-of (spatial ?lamp space /env))
                                 /(near (setup-cast victim)) /(around ?passage) /(min-m 0.0)
                                 /(max-m k-lamplighter-litter-off-m))
                      (setup-cast killer) ?lth-said ?lth-written))

; (lamplighter-bristle ?passage ?lamp) - a bristle off the killer's pigs, lying in ?passage on the ground of its lamp
; ?lamp, beside the dead man.
(define-func lamplighter-bristle (?passage ?lamp)
  (create-entity pig-bristle (find-spot pig-bristle /(on-floor-of (spatial ?lamp space /env))
                                            /(near (setup-cast victim)) /(around ?passage) /(min-m 0.0)
                                            /(max-m k-lamplighter-litter-off-m))))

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
  (setup-cast lamplighter (make-named-human (lamplighter-home) male [n Elias Pirouet]))
  (setup-spawn-file (setup-cast lamplighter) "Lamplighter_3.gr-spawn")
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
  (bind ?lw-found @nothing)
  (for-each ?lw-way (env-entities ?kind)
    (if (eq (attr ?lw-way address) ?address) (then (bind ?lw-found ?lw-way))))
  (check (substantial ?lw-found))
  ?lw-found)

; (lamplighter-tree ?street ?passage) - the tree Elias stood by when he saw the man: of the trees along
; ?street, the furthest from ?passage.
(define-func lamplighter-tree (?street ?passage)
  (bind ?lt-tree @nothing)
  (bind ?lt-far 0.0)
  (for-each ?lt-each (env-entities tree)
    (bind ?lt-off (distance ?lt-each ?passage))
    (if (and (< (distance ?lt-each ?street) k-lamplighter-along-street-m) (> ?lt-off ?lt-far))
        (then (bind ?lt-tree ?lt-each) (bind ?lt-far ?lt-off))))
  (check (substantial ?lt-tree))
  ?lt-tree)

; (lamplighter-lamp ?passage) - the passage's lamp: the street light nearest it.
(define-func lamplighter-lamp (?passage)
  (bind ?ll-lamp @nothing)
  (bind ?ll-near 1000000.0)
  (for-each ?ll-each (env-entities street-light)
    (bind ?ll-off (distance ?ll-each ?passage))
    (if (< ?ll-off ?ll-near) (then (bind ?ll-lamp ?ll-each) (bind ?ll-near ?ll-off))))
  (check (substantial ?ll-lamp))
  ?ll-lamp)

; (lamplighter-places) - the scene's Bond Street, Cooper's Passage and Tanner's Row, the tree on Bond
; Street Elias stood by, and the passage's lamp: [street, passage, row, tree, lamp], world things.
(define-func lamplighter-places ()
  (lamplighter-way street (addr /(street "Bond Street") /(place street))): ?lp-street
  (head (env-entities passage-way)): ?lp-passage
  (head (env-entities row-way)): ?lp-row
  [?lp-street ?lp-passage ?lp-row (lamplighter-tree ?lp-street ?lp-passage) (lamplighter-lamp ?lp-passage)])

; (lamplighter-pickaxe ?dead) - the murder weapon, a world thing the player can examine: a pickaxe stuck in
; the back of the dead man ?dead, gripped by his back, with the killer's prints on it.
(define-func lamplighter-pickaxe (?dead)
  (create-entity pickaxe (spatial ?dead bounds /env)): ?lp-pickaxe
  (spatial-write ?lp-pickaxe gripped-by (spatial ?dead back /env) /env)
  (repeat k-lamplighter-killer-prints
    (add-attr-item ?lp-pickaxe fingerprints (setup-cast killer)))
  ?lp-pickaxe)

; (lamplighter-named-victim) - the victim is Walter Pike.
(define-func lamplighter-named-victim ()
  (set-attr (setup-cast victim) name [n Walter Pike]))

; (lamplighter-dead ?passage ?lamp) - the victim lies dead in the middle of ?passage, stabbed before Elias saw the
; man come out of it. A way has no box or floor of its own, so the search is on the ground of its lamp ?lamp,
; banded to the passage.
(define-func lamplighter-dead (?passage ?lamp)
  (setup-cast victim): ?ld-victim
  (relocate ?ld-victim (find-spot ?ld-victim /(on-floor-of (spatial ?lamp space /env)) /(near ?passage)
                                  /(around ?passage) /(min-m 0.0) /(max-m 0.0)))
  (set-attr ?ld-victim death-cause stabbing)
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-killed-min) (die ?ld-victim))
  ?ld-victim)

; (lamplighter-night ?named) - Elias's quarter of an hour, in his own mind: his walk up Bond Street to
; the passage, the man he saw come out of the dim passage - tall, and limping as far as he could tell -
; walking off toward Tanner's Row until he lost sight of him, the passage's lamp he lit, and the dead man he came on in it near the old warehouse - Walter Pike, an acquaintance he likes, when ?named holds, else a man he
; does not know. The pickaxe he saw in the dead man's back is the one stuck there (lamplighter-pickaxe).
(define-func lamplighter-night (?named)
  (lamplighter-places): ?ln-places
  (lamplighter-dead (nth 1 ?ln-places) (nth 4 ?ln-places)): ?ln-victim
  (lamplighter-pickaxe ?ln-victim): ?ln-weapon
  (lamplighter-threat (nth 1 ?ln-places) (nth 4 ?ln-places)): ?ln-threat
  (lamplighter-bristle (nth 1 ?ln-places) (nth 4 ?ln-places)): ?ln-bristle
  (for-each ?ln-piece [?ln-weapon ?ln-threat ?ln-bristle] (add-attr-item ?ln-victim crime-evidence ?ln-piece))
  (bind ?ln-friend-name (flip ?named (attr (setup-cast victim-friend) name) @nothing))
  (enter-mind (setup-cast lamplighter))
  (begin-belief {@self job (o lamplighter {org (o /invent town-org [n Port Christie])} {job-id 1})})
  (observe (nth 0 ?ln-places)): ?ln-bond
  (observe (nth 1 ?ln-places)): ?ln-passage
  (observe (nth 2 ?ln-places)): ?ln-row
  (observe (nth 3 ?ln-places)): ?ln-tree
  (observe (nth 4 ?ln-places)): ?ln-lamp
  (observe ?ln-weapon): ?ln-pickaxe
  (bind ?ln-warehouse (o /invent warehouse (addr /(place warehouse) /(place-name [n the old warehouse]))))
  (observe /omniscient ?ln-victim): ?ln-dead
  (if ?named
      (then (begin-belief {?ln-dead name (attr ?ln-victim name)})
            (begin-belief {?ln-dead job (lamplighter-victim-job)})
            (seed-stance ?ln-dead like)
            (begin-belief {?ln-dead friend (lamplighter-named-only ?ln-friend-name)})))
  (bind ?ln-man (o /invent human))
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-sighting-min)
    (setup-seen {?ln-passage light-level dim})
    (setup-seen {?ln-man gender male})
    (setup-seen {?ln-man height tall})
    (setup-seen {?ln-man gait limping /likely}))
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-lit-min)
    (setup-implant-act {@self LIGHT ?ln-lamp /(at ?ln-passage)}
                       (lamplighter-minutes-ago k-lamplighter-lit-min) /succ)): ?ln-lit
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-walk-ended-min)
    (setup-implant-act {@self go-to ?ln-passage @nothing /(at ?ln-bond)}
                       (lamplighter-minutes-ago k-lamplighter-walk-began-min) /succ)): ?ln-going
  (add-causes ?ln-going ?ln-lit)
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-walk-ended-min)
    (setup-implant-act {@self WALK ?ln-passage /(at ?ln-bond)}
                       (lamplighter-minutes-ago k-lamplighter-entered-min) /succ)): ?ln-entering
  (add-causes ?ln-entering ?ln-going)
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-sighting-min)
    (setup-seen {?ln-man WALK ?ln-bond /(at ?ln-passage)} ?ln-tree)): ?ln-out
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-turned-min)
    (end-belief ?ln-out)
    (setup-seen {?ln-man WALK ?ln-row /(at ?ln-bond)} ?ln-tree)): ?ln-down
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-man-gone-min)
    (end-belief ?ln-down))
  (setup-as-of (lamplighter-minutes-ago k-lamplighter-found-min)
    (setup-seen {?ln-dead condition dead})
    (setup-seen {?ln-dead lie-in (o /invent blood)})
    (setup-seen {?ln-pickaxe stuck-in ?ln-dead back})
    (setup-seen {?ln-dead near ?ln-warehouse})
    (setup-implant-act {@self DISCOVER ?ln-dead /(at ?ln-passage)}
                       (lamplighter-minutes-ago k-lamplighter-found-min) /succ))
  (exit-mind))

; THE MOTIVE (GrymEngine Docs/case_accusation_plan.md, section 3), as the designed crime sim would have left it:
; forty days ago the victim lost to the killer at cards in the pub, before two men who played with them, and has
; owed him since; three days ago the killer wrote him that he would kill him unless he paid by tonight; two days
; ago the victim, rather than pay, meant to leave the island, and holds a ticket on tomorrow's steamer; tonight
; the killer carried out his terms. The two card players hold the debt they saw made; the victim's friend holds it
; as the victim told it him.

; (lamplighter-pub) - the pub the card game was played in: the world's first.
(define-func lamplighter-pub ()
  (head (env-entities pub-building)): ?lpub-pub
  (check (substantial ?lpub-pub))
  ?lpub-pub)

; (lamplighter-knows-by-name ?other) - @self knows the world one ?other by face and by name; his own of him.
(define-func lamplighter-knows-by-name (?other)
  (observe /omniscient ?other): ?lkn-other
  (begin-belief {?lkn-other name (attr ?other name)})
  ?lkn-other)

; (lamplighter-game-began) - when the card game began.
(define-func lamplighter-game-began ()
  (lamplighter-days-ago k-lamplighter-game-days))

; (lamplighter-game-ended) - when the card game ended.
(define-func lamplighter-game-ended ()
  (+ (lamplighter-game-began) (seconds k-lamplighter-game-min min)))

; (lamplighter-card-game ?pub) - @self played cards in ?pub, his own of the pub, for the game's length; his memory
; of the game.
(define-func lamplighter-card-game (?pub)
  (lamplighter-game-began): ?lcg-began
  (setup-as-of (lamplighter-game-ended)
    (setup-implant-act {@self PLAY-GAME /(at ?pub)} ?lcg-began /succ)))

; (lamplighter-saw-play ?man ?pub) - @self saw ?man, his own of him, play cards beside him in ?pub for the game's
; length; the sight.
(define-func lamplighter-saw-play (?man ?pub)
  (lamplighter-game-ended): ?lsp-ended
  (setup-as-of (lamplighter-game-began)
    (setup-seen {?man PLAY-GAME /(at ?pub)} ?pub)): ?lsp-seen
  (setup-as-of ?lsp-ended (end-belief ?lsp-seen))
  ?lsp-seen)

; (lamplighter-motive-cast) - the two men who played cards with the killer and his victim, and the victim's friend.
(define-func lamplighter-motive-cast ()
  (setup-cast gambler (make-named-human (lamplighter-gambler-home 0) male [n Jacob Le Cornu]))
  (setup-cast fellow-gambler (make-named-human (lamplighter-gambler-home 1) male [n Henry Renouf]))
  (setup-cast victim-friend (make-named-human (lamplighter-friend-home) male [n Thomas Gallichan]))
  (initialize-minds))

; (lamplighter-wood-street) - the scene's Wood Street, where the men the player may ask about the dead man are out
; tonight.
(define-func lamplighter-wood-street ()
  (lamplighter-way street (addr /(street "Wood Street") /(place street))))

; (lamplighter-stand-on ?man ?street ?near) - ?man stands on ?street's carriageway, on the ground, as near ?near as it
; has room.
(define-func lamplighter-stand-on (?man ?street ?near)
  (relocate ?man (find-spot ?man /(on-floor-of (spatial ?street space /env)) /(near ?near) /(around ?street)
                            /(min-m k-lamplighter-on-street-m) /(max-m k-lamplighter-on-street-m))))

; (lamplighter-out-on-wood-street) - the two card players stand together in the middle of Wood Street, and the
; victim's friend and the killer's former fiancee together beside them, out in the open road where the player can
; find them; the killer stays at home.
(define-func lamplighter-out-on-wood-street ()
  (lamplighter-wood-street): ?low-street
  (lamplighter-stand-on (setup-cast gambler) ?low-street ?low-street)
  (lamplighter-stand-on (setup-cast fellow-gambler) ?low-street (setup-cast gambler))
  (lamplighter-stand-on (setup-cast victim-friend) ?low-street (setup-cast fellow-gambler))
  (lamplighter-stand-on (setup-cast former-fiancee) ?low-street (setup-cast victim-friend)))

; (lamplighter-debtor ?pub) - the victim lost to the killer at cards in ?pub and owes him since; he holds the
; killer's terms as he read them, and, rather than pay, means to leave the island.
(define-func lamplighter-debtor (?pub)
  (lamplighter-threat-due): ?ldr-due
  (lamplighter-threat-window): ?ldr-window
  (enter-mind (setup-cast victim))
  (lamplighter-knows-by-name (setup-cast killer)): ?ldr-creditor
  (observe ?pub): ?ldr-pub
  (lamplighter-card-game ?ldr-pub): ?ldr-lost
  (setup-as-of (lamplighter-game-ended)
    (begin-belief {@self owe ?ldr-creditor})): ?ldr-debt
  (add-causes ?ldr-debt ?ldr-lost)
  (setup-as-of (lamplighter-threat-written)
    (begin-belief {?ldr-creditor terms @self
                   (consequence -{@self pay ?ldr-creditor <a-coin-pile k-lamplighter-threat-coins> /succ
                                        /(during ?ldr-window)}
                                {?ldr-creditor kill @self} ?ldr-due)})): ?ldr-terms
  (setup-as-of (lamplighter-days-ago k-lamplighter-leaving-days)
    (begin-belief {@self intent {@self emigrate}})): ?ldr-leaving
  (add-causes ?ldr-leaving ?ldr-terms)
  (exit-mind))

; (lamplighter-card-player ?player ?other ?pub) - ?player played cards in ?pub with the victim, the killer and the
; other card player ?other, knows them all by face and name, the victim and the killer acquaintances from the table,
; and holds that the victim owes the killer, as he saw him lose to him.
(define-func lamplighter-card-player (?player ?other ?pub)
  (enter-mind ?player)
  (lamplighter-knows-by-name (setup-cast victim)): ?lcp-debtor
  (lamplighter-knows-by-name (setup-cast killer)): ?lcp-creditor
  (seat-bond acquaintance ?lcp-debtor)
  (seat-bond acquaintance ?lcp-creditor)
  (observe ?pub): ?lcp-pub
  (lamplighter-card-game ?lcp-pub)
  (lamplighter-saw-play ?lcp-debtor ?lcp-pub): ?lcp-lost
  (lamplighter-saw-play ?lcp-creditor ?lcp-pub)
  (lamplighter-saw-play (lamplighter-knows-by-name ?other) ?lcp-pub)
  (setup-as-of (lamplighter-game-ended)
    (begin-belief {?lcp-debtor owe ?lcp-creditor})): ?lcp-debt
  (add-causes ?lcp-debt ?lcp-lost)
  (lamplighter-regular ?lcp-debtor ?lcp-pub)
  (lamplighter-regular ?lcp-creditor ?lcp-pub)
  (exit-mind))

; (lamplighter-regular ?man ?pub) - in @self's mind, ?man, whom he has seen at the tables of ?pub night after night,
; is keen on cards, goes there of an evening, and is reckless with his money: what the habit tally and the prudence
; classifier would have made of the games he saw him play.
(define-func lamplighter-regular (?man ?pub)
  (begin-belief {?man interest gaming})
  (begin-belief {?man frequent ?pub evening})
  (begin-belief {?man prudence lax}))

; (lamplighter-victim-job) - the dead man's job as those who know him hold it: a clerk at a shipping agent's.
(define-func lamplighter-victim-job ()
  (o clerk {org (o /invent shipping-agent [n Le Mesurier and Sons])} {job-id 1}))

; (lamplighter-named-only ?name) - one @self knows of only by his name ?name, read off the world man before @self's
; mind is entered.
(define-func lamplighter-named-only (?name)
  (o /invent human ?name))

; (lamplighter-friend) - the victim's friend, whom the victim told what he did and what he meant to do: he is a clerk;
; forty days back he played cards in the pub with the killer and the two card players, men the friend knows only by
; name, and lost to the killer, whom he owes since; two days back, rather than pay, he meant to leave the island, and
; had bought his passage.
(define-func lamplighter-friend ()
  (lamplighter-pub): ?lf-world-pub
  (attr (setup-cast killer) name): ?lf-creditor-name
  (attr (setup-cast gambler) name): ?lf-gambler-name
  (attr (setup-cast fellow-gambler) name): ?lf-fellow-name
  (enter-mind (setup-cast victim-friend))
  (lamplighter-knows-by-name (setup-cast victim)): ?lf-debtor
  (seat-bond friend ?lf-debtor)
  (begin-belief {?lf-debtor job (lamplighter-victim-job)})
  (lamplighter-named-only ?lf-creditor-name): ?lf-creditor
  (observe ?lf-world-pub): ?lf-pub
  (setup-as-of (lamplighter-game-began)
    (begin-belief {?lf-debtor PLAY-GAME /(at ?lf-pub)}): ?lf-lost
    (for-each ?lf-player [?lf-creditor (lamplighter-named-only ?lf-gambler-name)
                          (lamplighter-named-only ?lf-fellow-name)]
      (begin-belief {?lf-player PLAY-GAME /(at ?lf-pub)})))
  (setup-as-of (lamplighter-game-ended)
    (for-each ?lf-game (every {? PLAY-GAME /(at ?lf-pub)}) (end-belief ?lf-game)))
  (setup-as-of (lamplighter-days-ago k-lamplighter-told-friend-days)
    (begin-belief {?lf-debtor owe ?lf-creditor})): ?lf-debt
  (add-causes ?lf-debt ?lf-lost)
  (lamplighter-regular ?lf-debtor ?lf-pub)
  (setup-as-of (lamplighter-days-ago k-lamplighter-leaving-days)
    (begin-belief {?lf-debtor intent {?lf-debtor emigrate}})): ?lf-leaving
  (add-causes ?lf-leaving ?lf-debt)
  (setup-as-of (lamplighter-days-ago k-lamplighter-leaving-days)
    (begin-belief {?lf-debtor own (o /invent ferry-ticket)}))
  (exit-mind))

; (lamplighter-debts) - the debt, as the victim, the two card players and his friend hold it, before the night.
(define-func lamplighter-debts ()
  (lamplighter-pub): ?lds-pub
  (lamplighter-motive-cast)
  (lamplighter-debtor ?lds-pub)
  (lamplighter-card-player (setup-cast gambler) (setup-cast fellow-gambler) ?lds-pub)
  (lamplighter-card-player (setup-cast fellow-gambler) (setup-cast gambler) ?lds-pub)
  (lamplighter-friend))

; (lamplighter-ticket ?passage ?lamp) - the victim's ticket on tomorrow's steamer off the island, fallen from his coat
; in ?passage on the ground of its lamp ?lamp, beside him; the ticket.
(define-func lamplighter-ticket (?passage ?lamp)
  (setup-cast victim): ?ltk-victim
  (attr ?ltk-victim name): ?ltk-passenger
  (date (lamplighter-days-hence k-lamplighter-sailing-days)): ?ltk-sailing
  (create-entity ferry-ticket (find-spot ferry-ticket /(on-floor-of (spatial ?lamp space /env))
                                         /(near ?ltk-victim) /(around ?passage) /(min-m 0.0)
                                         /(max-m k-lamplighter-litter-off-m))): ?ltk-ticket
  (set-writing ?ltk-ticket (table-msg ferry-ticket-doc-table [[passenger ?ltk-passenger]
                                                              [destination [n Southampton]]
                                                              [sailing ?ltk-sailing]]))
  ?ltk-ticket)

; (lamplighter-killed) - in the killer's mind, the victim owes him since the card game; three days ago, as he wrote
; him, he set him his terms; tonight he carried them out in ?passage, and they are spent.
(define-func lamplighter-killed (?passage)
  (setup-cast victim): ?lkd-victim
  (lamplighter-threat-due): ?lkd-due
  (lamplighter-threat-window): ?lkd-window
  (lamplighter-minutes-ago k-lamplighter-killed-min): ?lkd-killed
  (lamplighter-pub): ?lkd-world-pub
  (enter-mind (setup-cast killer))
  (lamplighter-knows-by-name ?lkd-victim): ?lkd-debtor
  (observe ?lkd-world-pub): ?lkd-pub
  (observe ?passage): ?lkd-passage
  (lamplighter-card-game ?lkd-pub): ?lkd-won
  (lamplighter-saw-play ?lkd-debtor ?lkd-pub)
  (setup-as-of (lamplighter-game-ended)
    (begin-belief {?lkd-debtor owe @self})): ?lkd-debt
  (add-causes ?lkd-debt ?lkd-won)
  (setup-as-of (lamplighter-threat-written)
    (begin-belief {@self terms ?lkd-debtor
                   (consequence -{?lkd-debtor pay @self <a-coin-pile k-lamplighter-threat-coins> /succ
                                              /(during ?lkd-window)}
                                {@self kill ?lkd-debtor} ?lkd-due)})): ?lkd-terms
  (add-causes ?lkd-terms ?lkd-debt)
  (setup-as-of ?lkd-killed
    (setup-implant-act {@self kill ?lkd-debtor /(at ?lkd-passage)} ?lkd-killed /succ)): ?lkd-kill
  (add-causes ?lkd-kill ?lkd-terms)
  (setup-as-of ?lkd-killed (end-belief ?lkd-terms))
  (exit-mind))

; (lamplighter-motive) - what the night leaves of the motive: the victim's ticket beside him, and the killer's chain.
(define-func lamplighter-motive ()
  (lamplighter-places): ?lm-places
  (lamplighter-ticket (nth 1 ?lm-places) (nth 4 ?lm-places))
  (lamplighter-killed (nth 1 ?lm-places)))

; (lamplighter-player-by ?man) - the player beside ?man, a detective as he has already told him; the player.
(define-func lamplighter-player-by (?man)
  (make-player ?man male): ?lpby-player
  (introduced-as ?man ?lpby-player detective)
  ?lpby-player)

; (lamplighter-player-beside) - Elias stands on Bond Street by the tree and the player, a detective as
; he has already told him, beside him with his umbrella, lantern and pistol stowed about him; the player.
(define-func lamplighter-player-beside ()
  (lamplighter-places): ?lpb-places
  (relocate (setup-cast lamplighter) (find-spot (setup-cast lamplighter) /(near (nth 3 ?lpb-places))
                                          /(around (nth 0 ?lpb-places))
                                          /(min-m k-lamplighter-on-street-m)
                                          /(max-m k-lamplighter-on-street-m)))
  (lamplighter-player-by (setup-cast lamplighter)): ?lp-player
  (stow-new ?lp-player umbrella)
  (stow-new ?lp-player lantern)
  (stow-new ?lp-player pistol)
  ?lp-player)

; (lamplighter-at-corner) - Elias stands on Bond Street at the mouth of Cooper's Passage, by its lamp.
(define-func lamplighter-at-corner ()
  (lamplighter-places): ?lac-places
  (relocate (setup-cast lamplighter) (find-spot (setup-cast lamplighter) /(near (nth 4 ?lac-places)))))

; How hard it rains on the town the night Elias finds the dead man.
(define-const k-lamplighter-rain medium-strength)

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
; the player knows him Elias cannot say. The motive is all there.
(define-func lamplighter-acquaintance-setup ()
  (lamplighter-cast)
  (lamplighter-rain)
  (lamplighter-named-victim)
  (lamplighter-debts)
  (lamplighter-night @true)
  (lamplighter-motive)
  (lamplighter-out-on-wood-street))

(define-func lamplighter-acquaintance-player-setup ()
  (lamplighter-acquaintance-setup)
  (lamplighter-player-beside))

; (lamplighter-acquaintance-corner-setup) - Walter Pike, and Elias at the corner of Bond Street and
; Cooper's Passage, the player by the tree up the street looking down it at him: Elias must go to
; him to report it.
(define-func lamplighter-acquaintance-corner-setup ()
  (lamplighter-acquaintance-setup)
  (lamplighter-player-beside): ?lac-player
  (setup-spawn-file ?lac-player "1_NewDetective.gr-spawn")
  (lamplighter-at-corner)
  (face-toward ?lac-player (setup-cast lamplighter)))

; (lamplighter-known-player-setup) - Walter Pike, and Elias takes the player to know him: an
; acquaintance of the player's, as Elias holds it.
(define-func lamplighter-known-player-setup ()
  (lamplighter-acquaintance-setup)
  (lamplighter-player-beside): ?lk-player
  (enter-mind (setup-cast lamplighter))
  (observe ?lk-player): ?lk-seen
  (bind ?lk-walter (any /most-substantial {? name [n Walter Pike]}).subject)
  (begin-belief {?lk-seen acquaintance ?lk-walter})
  (exit-mind))

; (lamplighter-gambler-player-setup) - Walter Pike's night, the player beside Jacob Le Cornu in the pub, who played
; cards with him and Edwin Bowden.
(define-func lamplighter-gambler-player-setup ()
  (lamplighter-acquaintance-setup)
  (lamplighter-player-by (setup-cast gambler)))

; (lamplighter-friend-knows-grievance-setup) - Elias has found Walter Pike, and Thomas Gallichan holds Edwin Bowden
; humiliated by Walter: the man he supposes meant Walter harm (Merlin docs/knowledge_and_terms.md 4.12).
(define-func lamplighter-friend-knows-grievance-setup ()
  (lamplighter-acquaintance-player-setup)
  (enter-mind (setup-cast victim-friend))
  (bind ?lfa-walter (any /most-substantial {? name [n Walter Pike]}).subject)
  (bind ?lfa-edwin (any /most-substantial {? name [n Edwin Bowden]}).subject)
  (begin-belief {?lfa-edwin emotion humiliation ?lfa-walter})
  (exit-mind))

; (lamplighter-friend-player-setup) - Walter Pike's night, the player beside Thomas Gallichan, his friend, in the pub.
(define-func lamplighter-friend-player-setup ()
  (lamplighter-acquaintance-setup)
  (lamplighter-player-by (setup-cast victim-friend)))
