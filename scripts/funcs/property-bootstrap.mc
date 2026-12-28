; ----------------------------------------------------------------------------
; property_bootstrap.mc - the world-gen property + civic seed, authored as a MINDLESS
; (define-func) town-startup calls ONCE, mindless (no actor - abs mind;
; @self would resolve to @fail, so this func never uses it).
;
;  (1) builds the singleton for-sale-listings REGISTER (one [building] row per premises,
;      all vacant at seed) the house-agency holds. A record names a building by its
;      address and a person by his name, never by an object: the page outlives the thing.
;  (2) CHARTERS every org the town opens with - each public-orgs / cornerstone-businesses
;      kind - on a free building of its kind: articles + staff book, no owner. A founder
;      takes one up at world-gen (seat-founding-heads).
;  (3) files a title deed per building, owned by nobody, on the land registry's stack.
; Every org files its articles-of-incorporation on the company registry's incorporation-stack.
; ----------------------------------------------------------------------------

(define-func seed-property ()
  ; The singleton for-sale register, created once in the first building's room.
  (for-each ?b0 (env-entities building)
    (if (and (spatial ?b0 room /env) (= (count (env-entities for-sale-listings)) 0))
      (then
        (create-entity for-sale-listings (seed-rest-spot ?b0 for-sale-listings)): ?reg0
        (table-init ?reg0 building)
        (break))))
  ; Every premises is on the market at seed: a building with rooms of its own or units to let, and
  ; each unit a business may take.
  (for-each ?b (env-entities building)
    (if (or (spatial ?b room /env) (not (empty (spatial ?b parts unit /env))))
      (then
        (for-each ?reg (env-entities for-sale-listings)
          (table-add ?reg building (attr ?b address))))))
  (for-each ?premises (env-entities commercial-unit)
    (for-each ?reg (env-entities for-sale-listings)
      (table-add ?reg building (attr ?premises address))))
  ; Per-building MAIL PILES: the INCOMING pile letters are delivered to, and the OUTGOING
  ; pile a sender deposits into (the mail service drains it each morning and teleports each
  ; letter to the incoming pile of the address written on it). The ontology already declares
  ; outgoing-mail-stack as 'seeded at world setup' - nothing seeded either, so every
  ; (find-thing mail-stack ..) searched a building, found nothing and concluded /fail, and
  ; read-mail could only ever end /fail: 0 successes town-wide over a 2yr run. That dead
  ; channel is what held the recruiting officer's office round to ONE round in two years -
  ; its gate re-arms on (days-since-last <{@self read-mail ?wp /succ}>:@o), which never reset.
  ; A building of units has a pair per unit - each household gets its own post - and one without
  ; has a pair of its own.
  (for-each ?mb (env-entities building)
    (spatial ?mb parts unit /env): ?units
    (for-each ?household (flip (empty ?units) ?mb ?units)
      (spatial ?household room /env): ?mroom
      (if ?mroom
        (then
          (create-entity mail-stack (seed-rest-spot ?household mail-stack))
          (create-entity outgoing-mail-stack (seed-rest-spot ?household outgoing-mail-stack))))))
  ; ADDRESS-SIGNS: a fixture of every addressed building; the sign carries no text of its
  ; own - it shows its building's address.
  (for-each ?ab (env-entities building)
    (if (substantial (attr ?ab address))
      (then (create-entity address-sign @nothing ?ab))))
  ; Every org the town OPENS WITH is CHARTERED here: premises claimed off the register,
  ; articles filed on the incorporation stack, staff book created - and no owner entry. A
  ; founder steps into one at world-gen once minds are live (seat-founding-heads).
  ; company-registry is chartered FIRST - its premises seat the incorporation stack every
  ; other charter is filed on.
  (charter-org company-registry)
  (for-each-row public-orgs /(kind ?pk)
    (charter-org ?pk))
  (for-each-row cornerstone-businesses /(kind ?ck)
    (charter-org ?ck))
  (seed-land-registry)
  (restock-bars)
  (restock-venues)
  (seed-study-books))

; charter-org - file one org's charter on free premises of its kind. A no-op if the town
; already holds a charter of this kind (the census counts charters, headed or not, so a kind
; is chartered once) or if no free premises of the right kind are left on the register. The
; deed stays UNOWNED: taking a post is not buying the premises, and pulling the row off the
; register is what stops anyone else claiming them.
(define-func charter-org (?kind)
  (if (= (count-orgs-isa ?kind) 0)
    (then
      (free-premises-for ?kind): ?cplace
      (if (substantial ?cplace)
        (then
          (spatial ?cplace room /env): ?croom
          (if (= (count (env-entities incorporation-stack)) 0)
            (then (create-entity incorporation-stack (seed-rest-spot ?cplace incorporation-stack))))
          (create-entity articles-of-incorporation ?croom): ?art
          (create-entity employee-register (seed-rest-spot ?cplace employee-register)): ?creg
          (establish-posts ?creg ?kind)
          (delist ?cplace)
          (table-match businesses org-kind ?kind name ?cname)
          (name-premises ?cplace ?kind ?cname)
          (file-articles ?art ?kind ?cname ?cplace ?creg))))))

; free-premises-for ?org-kind - the first building or unit on the for-sale register of the premises
; kind the businesses table gives ?org-kind (an office when it names none), or @nothing.
(define-func free-premises-for (?org-kind)
  (flip (table-match businesses org-kind ?org-kind premises ?fp-bk) ?fp-bk office): ?fp-kind
  (bind ?found @nothing)
  (for-each ?fp-reg (env-entities for-sale-listings)
    (for-each ?fp-b (env-entities ?fp-kind)
      (if (table-match (attr ?fp-reg writing) building (attr ?fp-b address))
        (then
          (bind ?found ?fp-b)
          (break)))))
  ?found)

; seed-land-registry - a title deed per building, owned by nobody, filed on a title-deed stack
; in the land registry's premises.
(define-func seed-land-registry ()
  (headless-charter land-registry): ?slr-art
  (check (substantial ?slr-art))
  (articles-premises ?slr-art): ?slr-place
  (spatial ?slr-place room /env): ?slr-room
  (create-entity title-deed-stack (seed-rest-spot ?slr-place title-deed-stack)): ?slr-stack
  (for-each ?b (env-entities building)
    (attr ?b address): ?slr-addr
    (create-entity title-deed ?slr-room): ?slr-deed
    (set-writing ?slr-deed (table-msg title-deed-doc-table [[building ?slr-addr]]))
    (push ?slr-deed ?slr-stack)))

; Labour market: the staff establishment an org carries when nothing authors one. The
; public orgs declare their headcount (public-orgs employee-count); a cornerstone or
; emergent business does not, so it is chartered with this many staff posts.
(define-const k-default-staff-posts 2)

; name-premises - an org that NAMES its premises (businesses names-premises = yes: a pub, a
; shop, a factory) writes its name into their address, and so into the address of every unit
; and room in them; a shop's name is no part of the flats' above it. The name is the PREMISES'
; from then on - premises already named keep it (first namer wins; a later tenant works "at the
; Laughing Pig").
(define-func name-premises (?place ?org-kind ?org-name)
  (do
    (table-match businesses org-kind ?org-kind names-premises ?np-names)
    (if (and (substantial ?org-name)
             (= ?np-names yes)
             (nothing (address-place-name (attr ?place address))))
      (then (set-place-name ?place ?org-name)))))

; delist ?place - pull the row of the building or unit ?place off every for-sale register.
(define-func delist (?place)
  (for-each ?listings (env-entities for-sale-listings)
    (table-remove ?listings building (attr ?place address))))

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
    (set-writing ?art (table-msg articles-doc-table [[org-kind ?fa-kind] [org-name ?fa-name]
                                                [workplace ?fa-addr] [register ?fa-book-kind]]))
    (head (env-entities incorporation-stack)): ?fa-ist
    (check ?fa-ist)
    (push ?art ?fa-ist)))

; establish-posts - stamp a fresh register with THE schema and file the org's authored
; staff posts on it, all vacant. The header and the rows that fill it are written
; together, in one place: spelled per-site, they drifted (`line` against `job-id`) and
; every business's establishment came out blank.
(define-func establish-posts (?reg ?org-kind)
  (do
    (table-init ?reg job-id job worker level hiring-date offered offer-date advertise-date shift)
    (if (table-match org-staffing org-kind ?org-kind staff-role ?ep-role)
      (then
        (bind ?ep-line 0)
        (repeat (flip (table-match public-orgs kind ?org-kind employee-count ?ep-n)
                      ?ep-n
                      k-default-staff-posts)
          (do
            (bind ?ep-line (+ ?ep-line 1))
            (table-add ?reg job-id ?ep-line worker @nothing job ?ep-role
                            shift (draw-shift ?ep-role))))))))

; Every study is shelved with a few books, drawn from the reading particulars.
(define-const k-study-books 3)

(define-func seed-study-books ()
  (for-each ?study (env-entities study)
    (repeat k-study-books
      (bind ?genre (table-sample-weighted reading-particulars particular draw))
      (if (find-spot ?genre /(on-floor-of ?study)): ?spot
          (then (create-entity ?genre ?spot))))))

; Where world-gen sets a new ?kind down on a table in ?place: a free spot on a writing-desk or
; table in any of its rooms, @fail when none has room. Mindless: the world is read as it stands
; and nothing is claimed - each call sees what the calls before it placed.
(define-func seed-table-spot (?place ?kind)
  (bind ?found @fail)
  (for-each ?room (spatial ?place rooms /env)
    (if (is-spot ?found) (then (break)))
    (for-each ?surface (spatial ?room contents furniture /env)
      (if (and (or (is-a ?surface writing-desk) (is-a ?surface table))
               (find-spot ?kind /(on-top-of ?surface)): ?spot)
        (then
          (bind ?found ?spot)
          (break)))))
  ?found)

; Where world-gen sets a new ?kind down in ?place: on a table (seed-table-spot), else a room's floor.
(define-func seed-rest-spot (?place ?kind)
  (seed-table-spot ?place ?kind): ?found
  (flip (is-spot ?found) ?found (spatial ?place room /env)))
