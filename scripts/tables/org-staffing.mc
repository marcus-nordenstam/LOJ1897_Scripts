; org_staffing - the staff occupation each org kind RECRUITS for, read below when
; an org files its staff establishment. An org advertises the occupation it NEEDS
; and ONLY that: each org discloses its staff role here, and there is no fallback.
;
;   org-kind    - the org kind, [k org <leaf>] (the KEY, matching the org kind the
;                 founding path resolves).
;   staff-role  - the occupation this org hires (the HEAD/owner is founded, never
;                 hired, so it is not listed): a scoped job kind [k job <leaf>]
;                 matching an occupations.mc row. One primary staff role per org
;                 (headcount lives in public_orgs employee-count); an org needing a
;                 second distinct role (restaurant cook, newspaper printer) is a
;                 future multi-role extension.
(define-table org_staffing
  (fields org-kind staff-role)

  ;; --- Civic (gov / edu / cultural): head is the superintendent/priest/principal
  (record [k church-org]           [k clerk])
  (record [k hospital-org]         [k nurse])
  (record [k agency]           [k clerk])
  (record [k state-school]     [k teacher])
  (record [k private-school]   [k teacher])
  (record [k university]       [k professor])
  (record [k land-registry]    [k clerk])
  (record [k company-registry] [k clerk])
  (record [k library-org]          [k clerk])
  (record [k museum-org]           [k clerk])
  (record [k theatre-org]          [k clerk])
  (record [k meeting-hall-org]     [k clerk])
  (record [k sports-ground-org]    [k gardener])

  ;; --- Financial / professional offices: the principals (banker / solicitor /
  ;;     agent) are may-own owners; the hired hands are clerks.
  (record [k bank-org]             [k clerk])
  (record [k solicitor-firm]   [k clerk])
  (record [k house-agency]     [k clerk])
  (record [k insurance-co]     [k clerk])
  (record [k shipping-agent]   [k clerk])

  ;; --- Industrial / press ---
  (record [k factory-org]          [k factory-worker])
  (record [k newspaper-org]        [k journalist])

  ;; --- Retail (proprietor owns; a shop-clerk mans the counter) ---
  (record [k grocer]           [k shop-clerk])
  (record [k bookseller]       [k shop-clerk])
  (record [k pawnbroker]       [k shop-clerk])
  (record [k antiques-shop]    [k shop-clerk])
  (record [k apothecary-org]       [k shop-clerk])
  (record [k barbershop-org]       [k barber])

  ;; --- Hospitality / leisure ---
  (record [k restaurant-org]       [k waiter])
  (record [k pub-org]              [k bartender])
  (record [k hotel-org]            [k maid])
  (record [k race-club]        [k jockey]))
