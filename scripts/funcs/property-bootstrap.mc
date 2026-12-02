; ----------------------------------------------------------------------------
; property_bootstrap.mc - the world-gen property + civic seed, authored as a MINDLESS
; (define-func) town-startup calls ONCE, mindless (no actor - abs mind;
; @self would resolve to @fail, so this func never uses it).
;
;  (1) builds the singleton for-sale-listings REGISTER (one [building] row per premises,
;      all vacant at seed) the house-agency holds. A record names a building by its
;      address and a person by his name, never by an object: the page outlives the thing.
;  (2) CHARTERS every org the town opens with - each public_orgs / cornerstone_businesses
;      kind - on a free building of its kind: articles + staff book, no owner. A founder
;      takes one up at world-gen (seat-founding-heads).
;  (3) files a title deed per building, owned by nobody, on the land registry's stack.
; Every org files its articles-of-incorporation on the company registry's incorporation-stack.
; ----------------------------------------------------------------------------

(define-func seed_property ()
  ; The singleton for-sale register, created once in the first building's room.
  (for-each ?b0 (env-entities [k building])
    (tolerate (premises-place ?b0)): ?p0
    (if (and (substantial ?p0) (spatial ?p0 room /env) (= (count (env-entities [k for-sale-listings])) 0))
      (then
        (create-entity [k for-sale-listings] (seed-rest-spot ?p0 [k for-sale-listings])): ?reg0
        (table-init ?reg0 building)
        (break))))
  ; Every premises is on the market at seed: a building with rooms of its own or units to let.
  (for-each ?b (env-entities [k building])
    (if (or (spatial ?b room /env) (not (empty (spatial ?b parts [k unit] /env))))
      (then
        (for-each ?reg (env-entities [k for-sale-listings])
          (table-add ?reg building (attr ?b address))))))
  ; Per-building MAIL PILES: the INCOMING pile letters are delivered to, and the OUTGOING
  ; pile a sender deposits into (the mail service drains it each morning and teleports each
  ; letter to the incoming pile of the address written on it). The ontology already declares
  ; outgoing-mail-stack as 'seeded at world setup' - nothing seeded either, so every
  ; (find-thing [k mail-stack] ..) searched a building, found nothing and concluded /fail, and
  ; read-mail could only ever end /fail: 0 successes town-wide over a 2yr run. That dead
  ; channel is what held the recruiting officer's office round to ONE round in two years -
  ; its gate re-arms on (days-since-last <{@self read-mail ?wp /succ}>:@o), which never reset.
  ; A building of units has a pair per unit - each household gets its own post - and one without
  ; has a pair of its own.
  (for-each ?mb (env-entities [k building])
    (spatial ?mb parts [k unit] /env): ?units
    (for-each ?household (flip (empty ?units) ?mb ?units)
      (spatial ?household room /env): ?mroom
      (if ?mroom
        (then
          (create-entity [k mail-stack] (seed-rest-spot ?household [k mail-stack]))
          (create-entity [k outgoing-mail-stack] (seed-rest-spot ?household [k outgoing-mail-stack]))))))
  ; ADDRESS-SIGNS: a fixture of every addressed building; the sign carries no text of its
  ; own - it shows its building's address.
  (for-each ?ab (env-entities [k building])
    (if (substantial (attr ?ab address))
      (then (create-entity [k address-sign] @nothing ?ab))))
  ; Every org the town OPENS WITH is CHARTERED here: premises claimed off the register,
  ; articles filed on the incorporation stack, staff book created - and no owner entry. A
  ; founder steps into one at world-gen once minds are live (seat-founding-heads).
  ; company-registry is chartered FIRST - its premises seat the incorporation stack every
  ; other charter is filed on.
  (charter-org [k company-registry])
  (for-each-row public_orgs [/kind ?pk]
    (charter-org ?pk))
  (for-each-row cornerstone_businesses [/kind ?ck]
    (charter-org ?ck))
  (seed-land-registry)
  (restock-bars)
  (restock-venues)
  (seed-study-books))

; charter-org - file one org's charter on a free building of its kind. A no-op if the town
; already holds a charter of this kind (the census counts charters, headed or not, so a kind
; is chartered once) or if no free building of the right kind is left on the register. The
; deed stays UNOWNED: taking a post is not buying the premises, and pulling the row off the
; register is what stops anyone else claiming them.
(define-func charter-org (?kind)
  (if (= (count-orgs-isa ?kind) 0)
    (then
      (free-premises-for ?kind): ?bldg
      (if (substantial ?bldg)
        (then
          (premises-place ?bldg): ?cplace
          (spatial ?cplace room /env): ?croom
          (if (= (count (env-entities [k incorporation-stack])) 0)
            (then (create-entity [k incorporation-stack] (seed-rest-spot ?cplace [k incorporation-stack]))))
          (create-entity [k articles-of-incorporation] ?croom): ?art
          (create-entity [k employee-register] (seed-rest-spot ?cplace [k employee-register])): ?creg
          (establish-posts ?creg ?kind)
          (delist ?bldg)
          (table-match businesses org-kind ?kind name ?cname)
          (name-premises ?bldg ?kind ?cname)
          (file-articles ?art ?kind ?cname ?cplace ?creg))))))

; free-premises-for ?org-kind - the first building on the for-sale register of the premises
; kind the businesses table gives ?org-kind (an office when it names none), or @nothing.
(define-func free-premises-for (?org-kind)
  (flip (table-match businesses org-kind ?org-kind building ?fp-bk) ?fp-bk [k office]): ?fp-kind
  (bind @nothing ?found)
  (for-each ?fp-reg (env-entities [k for-sale-listings])
    (for-each ?fp-b (env-entities ?fp-kind)
      (if (table-match (attr ?fp-reg writing) building (attr ?fp-b address))
        (then
          (bind ?fp-b ?found)
          (break)))))
  ?found)

; seed-land-registry - a title deed per building, owned by nobody, filed on a title-deed stack
; in the land registry's premises.
(define-func seed-land-registry ()
  (headless-charter [k land-registry]): ?slr-art
  (check (substantial ?slr-art))
  (articles-premises ?slr-art): ?slr-bldg
  (premises-place ?slr-bldg): ?slr-place
  (spatial ?slr-place room /env): ?slr-room
  (create-entity [k title-deed-stack] (seed-rest-spot ?slr-place [k title-deed-stack])): ?slr-stack
  (for-each ?b (env-entities [k building])
    (attr ?b address): ?slr-addr
    (create-entity [k title-deed] ?slr-room): ?slr-deed
    (set-writing ?slr-deed (table-msg [] title_deed_doc_table [[building ?slr-addr]]))
    (push ?slr-deed ?slr-stack)))

; Labour market: the staff establishment an org carries when nothing authors one. The
; public orgs declare their headcount (public_orgs employee-count); a cornerstone or
; emergent business does not, so it is chartered with this many staff posts.
(define-const k-default-staff-posts 2)

; name-premises - an org that NAMES its building (businesses names-building = yes: a pub, a
; hotel, a factory) writes its name into the building's address, and so into the address of
; every unit and room in it. The name is the BUILDING's from then on - a building already
; named keeps its name (first namer wins; a later tenant works "at the Laughing Pig").
(define-func name-premises (?bldg ?org-kind ?org-name)
  (do
    (table-match businesses org-kind ?org-kind names-building ?np-names)
    (if (and (substantial ?org-name)
             (= ?np-names yes)
             (nothing (address-place-name (attr ?bldg address))))
      (then (set-place-name ?bldg ?org-name)))))

; delist ?b - pull building ?b's row off every for-sale register.
(define-func delist (?b)
  (for-each ?listings (env-entities [k for-sale-listings])
    (table-remove ?listings building (attr ?b address))))

; file-articles - write an org's articles and file them at the companies house (the company
; registry's incorporation stack), not the org's own premises - the town's org record lives
; there. The page names the founder by his name (@nothing for a charter), the premises by
; their address and the book by its kind; the book itself is titled with the org's name,
; which is how a reader of the articles knows it when he sees it.
(define-func file-articles (?art ?fa-kind ?fa-name ?fa-wp ?fa-book)
  (do
    (set-attr ?fa-book title ?fa-name)
    (attr ?fa-wp address): ?fa-addr
    (kind ?fa-book): ?fa-book-kind
    (set-writing ?art (table-msg [] articles_doc_table [[org-kind ?fa-kind] [org-name ?fa-name]
                                                [workplace ?fa-addr] [register ?fa-book-kind]]))
    (head (env-entities [k incorporation-stack])): ?fa-ist
    (check ?fa-ist)
    (push ?art ?fa-ist)))

; establish-posts - stamp a fresh register with THE schema and file the org's authored
; staff posts on it, all vacant. The header and the rows that fill it are written
; together, in one place: spelled per-site, they drifted (`line` against `job-id`) and
; every business's establishment came out blank.
(define-func establish-posts (?reg ?org-kind)
  (do
    (table-init ?reg job-id job worker level hiring-date offered offer-date advertise-date shift)
    (if (table-match org_staffing org-kind ?org-kind staff-role ?ep-role)
      (then
        (bind 0 ?ep-line)
        (repeat (flip (table-match public_orgs kind ?org-kind employee-count ?ep-n)
                      ?ep-n
                      k-default-staff-posts)
          (do
            (bind (+ ?ep-line 1) ?ep-line)
            (table-add ?reg job-id ?ep-line worker @nothing job ?ep-role
                            shift (draw-shift ?ep-role))))))))

; Every study is shelved with a few books, drawn from the reading particulars.
(define-const k-study-books 3)

(define-func seed-study-books ()
  (for-each ?study (env-entities [k study])
    (repeat k-study-books
      (bind (table-sample-weighted reading_particulars particular draw) ?genre)
      (if (find-spot ?genre [/on_floor_of ?study]): ?spot
          (then (create-entity ?genre ?spot))))))

; Where world-gen sets a new ?kind down on a table in ?place: a free spot on a writing-desk or
; table in any of its rooms, @fail when none has room. Mindless: the world is read as it stands
; and nothing is claimed - each call sees what the calls before it placed.
(define-func seed-table-spot (?place ?kind)
  (bind @fail ?found)
  (for-each ?room (spatial ?place rooms /env)
    (if (is-spot ?found) (then (break)))
    (for-each ?surface (spatial ?room contents [k furniture] /env)
      (if (or (is-a ?surface [k writing-desk]) (is-a ?surface [k table]))
        (then
          (if (find-spot ?kind [/on_top_of ?surface]): ?spot
            (then
              (bind ?spot ?found)
              (break)))))))
  ?found)

; Where world-gen sets a new ?kind down in ?place: on a table (seed-table-spot), else a room's floor.
(define-func seed-rest-spot (?place ?kind)
  (seed-table-spot ?place ?kind): ?found
  (flip (is-spot ?found) ?found (spatial ?place room /env)))
