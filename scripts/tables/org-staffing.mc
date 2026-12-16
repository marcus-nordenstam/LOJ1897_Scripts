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
  (record church-org           clerk)
  (record hospital-org         nurse)
  (record agency           clerk)
  (record state-school     teacher)
  (record private-school   teacher)
  (record university       professor)
  (record land-registry    clerk)
  (record company-registry clerk)
  (record library-org          clerk)
  (record museum-org           clerk)
  (record theatre-org          clerk)
  (record meeting-hall-org     clerk)
  (record sports-ground-org    gardener)

  ;; --- Financial / professional offices: the principals (banker / solicitor /
  ;;     agent) are may-own owners; the hired hands are clerks.
  (record bank-org             clerk)
  (record solicitor-firm   clerk)
  (record house-agency     clerk)
  (record insurance-co     clerk)
  (record shipping-agent   clerk)

  ;; --- Industrial / press ---
  (record factory-org          factory-worker)
  (record newspaper-org        journalist)

  ;; --- Retail (proprietor owns; a shop-clerk mans the counter) ---
  (record grocer           shop-clerk)
  (record bookseller       shop-clerk)
  (record pawnbroker       shop-clerk)
  (record antiques-shop    shop-clerk)
  (record apothecary-org       shop-clerk)
  (record barbershop-org       barber)

  ;; --- Hospitality / leisure ---
  (record restaurant-org       waiter)
  (record pub-org              bartender)
  (record hotel-org            maid)
  (record race-club        jockey))
