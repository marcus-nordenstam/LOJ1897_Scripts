; ----------------------------------------------------------------------------
; founder-generation.mc - the part of world-gen that needs live minds: the town's charters
; arrive headed, its households founded and its parish joined. Each is a belief a founder
; already holds on the first morning, minted into each mind by entering it - never decided by
; a rule, so nothing here competes, proposes or deliberates. The founding couples are not wed
; here: they are pledged (seed-founding-matches, life-seeds.mc) and wed in the first window.
; Called by the startup func after (initialize-minds): a human cannot be the target of
; another mind's belief before the minds have perceived themselves.
; ----------------------------------------------------------------------------

; seat-founding-heads - every founder old enough to head an institution takes up the first
; headless charter his class qualifies for, public orgs before businesses, one each.
(define-func seat-founding-heads ()
  (for-each ?h (env-entities [k human])
    (seat-founding-head ?h)))

(define-func seat-founding-head (?h)
  (enter-mind ?h)
  (any {@self age ?age})
  (if (>= ?age k-founding-head-age-min)
    (then
      (bind (headless-charter-for-self public_orgs) ?sfh-art)
      (if (not (substantial ?sfh-art))
        (then (bind (headless-charter-for-self cornerstone_businesses) ?sfh-art)))
      (if (substantial ?sfh-art)
        (then (take-up-charter ?sfh-art (charter-head-pos ?sfh-art))))))
  (exit-mind))

; headless-charter-for-self ?table - the first headless charter among ?table's kinds whose
; class floor @self meets, or @nothing.
(define-func headless-charter-for-self (?table)
  (bind @nothing ?found)
  (for-each-row ?table [/kind ?hcs-kind] [/class-floor ?hcs-cf]
    (headless-charter ?hcs-kind): ?hcs-art
    (if (and (substantial ?hcs-art) (>= (cond
                                          (case {@self class-situation [k upper]}  2)
                                          (case {@self class-situation [k middle]} 1)
                                          (case {@self class-situation [k lower]}  0)
                                          (else -1)) (switch (kind ?hcs-cf)
                                                       (on [k upper]  2)
                                                       (on [k middle] 1)
                                                       (else 0))))
      (then
        (bind ?hcs-art ?found)
        (break))))
  ?found)

; charter-head-pos ?art - the head's job for the org kind ?art charters.
(define-func charter-head-pos (?art)
  (doc-table-match (attr ?art writing) articles_doc_table [/org-kind ?chp-kind])
  (cond (case (table-match public_orgs kind ?chp-kind head-pos ?chp-hp) ?chp-hp)
        (case (table-match cornerstone_businesses kind ?chp-kind head-pos ?chp-cb) ?chp-cb)
        (else @nothing)))

; take-up-charter - @self heads an org the town already chartered: the premises, articles and
; staff book exist and only the head seat is open, so heading it is his name entered as the
; articles' owner and his seat on the book. The deed is NOT claimed - taking a post is not buying the
; premises.
(define-func take-up-charter (?art ?head-role)
  (articles-premises ?art): ?tuc-wp
  (articles-register ?art): ?tuc-reg
  (check (substantial ?tuc-wp))
  (check (substantial ?tuc-reg))
  (take-premises ?tuc-wp)
  (name @self): ?tuc-name
  (add-table-entry ?art (table-entry articles_doc_table owners
                          [[owner ?tuc-name] [is-org @false] [struck @false]]))
  (seat-org-head ?art ?tuc-wp ?tuc-reg ?head-role))

; join-parishes - every founder belongs to the parish: he knows the church org by its articles,
; as its head does (seat-org-head), and is a member of it.
(define-func join-parishes ()
  (bind @nothing ?jp-art)
  (for-each ?art (env-entities [k articles-of-incorporation])
    (doc-table-match (attr ?art writing) articles_doc_table [/org-kind ?jp-kind])
    (if (is-a ?jp-kind [k church-org])
        (then
          (bind ?art ?jp-art)
          (break))))
  (if (substantial ?jp-art)
      (then
        (for-each ?h (env-entities [k human])
          (join-parish ?h ?jp-art)))))

(define-func join-parish (?h ?art)
  (enter-mind ?h)
  (observe ?art): ?jp-seen-art
  (adopt-aoc ?jp-seen-art)
  (o {?jp-seen-art declares-org @o}): ?jp-church
  (begin-belief {@self member-of ?jp-church})
  (exit-mind))

; The youngest a founder may be and still head one of the town's chartered institutions.
(define-const k-founding-head-age-min 25)

; take-premises - the head takes possession of the org's building: he SEES it and its rooms,
; and seeing a room teaches its whole containment chain - its unit, the building, the exterior.
; Owning the premises stands in for exploring them.
(define-func take-premises (?wp)
  (do
    (observe ?wp)
    (for-each ?room (spatial ?wp rooms /env)
      (observe ?room))))

; seat-org-head - the MENTAL half of founding, shared by every route into a head seat. The
; head gets his org object the same way anyone else does: he LOOKS AT the articles and READS
; them through adopt-aoc, the one decoder (ORIENT and hire-beliefs call it too) - no
; privileged minting. adopt-aoc anchors the org to the articles, so the org is READ BACK off
; that anchor rather than searched for a second time. Heading is NOT employment - no salary.
(define-func seat-org-head (?art ?wp ?reg ?head-role)
  (do
    (observe ?art): ?soh-art
    (observe ?reg)
    (observe ?wp): ?soh-wp
    (adopt-aoc ?soh-art)
    (o {?soh-art declares-org @o}): ?org
    (begin-belief {?org record ?soh-art})
    (fill-post ?reg ?head-role [k senior])
    (begin-belief {?soh-wp occupant @self})
    ; The head's seat is a ledger line like any other - keyed on it, so his own job object
    ; is the one every later reader of this book lands on.
    (if (table-match (attr ?reg writing) worker (name @self) job ?head-role job-id ?soh-line
                                          shift ?soh-shift)
        (then
          (o ?head-role <job-seat ?org ?soh-line>): ?job
          (begin-belief {?job org ?org})
          (begin-belief {?job job-id ?soh-line})
          (begin-belief {@self job ?job})
          (begin-belief {?job level [k senior]})
          (begin-belief {?job since (time year)})
          (stamp-shift-hours ?job ?head-role ?soh-shift)))))

(define-func articles-register (?art)
  (bind @nothing ?found)
  (articles-premises ?art): ?ar-wp
  (doc-table-match (attr ?art writing) articles_doc_table [/org-name ?ar-name] [/register ?ar-kind])
  (for-each ?book (env-entities ?ar-kind)
    (if (and (= (attr ?book title) ?ar-name)
             (or (spatial ?book building ?ar-wp /env) (spatial ?book unit ?ar-wp /env)))
      (then
        (bind ?book ?found)
        (break))))
  ?found)
