; ----------------------------------------------------------------------------
; occupations.mc - the job catalog as authored config (a (define-table ...) with
; NAMED records, like businesses / cornerstone_businesses). Loaded from
; tables/ into the .mc catalog; consumed by the (select-row ...)
; hiring match in hire_errand_act.mc - there is NO bespoke C++ parser, struct,
; or catalog (the old hsim_occupations.{h,cc} loader was deleted).
;
; One row per job (a named record: unlisted fields take the (defaults ...) fill):
;   job            - the job kind, [k job <leaf>] (the KEY; matches concepts.mon).
;   class-floor    - minimum class allowed (HARD hiring gate).
;   business-type  - the org kind that hosts this post, or `none` = generic (a
;                    cook / clerk / maid works anywhere).
;                    A post with NO business-type (landlord / proprietor) is entered
;                    by FOUNDING, never hired.
;   req-repute     - HARD: minimum reputation band, or `none`. Trust-sensitive
;                    posts (banking, clerical, the professions) gate on a PROVEN
;                    band - an unappraised repute fails the gate.
;   req-skill + band - HARD: must hold {@self skill-level <domain>} at >= the rung
;                    (beginner < competent < proficient < virtuoso), or `none`, so
;                    this doubles as the EXPERIENCE requirement. ONLY gate
;                    ADVANCED rungs - an ENTRY job must NOT require its own domain
;                    (you learn it on the job), or nobody could be hired into it.
;   pref-trait1/2 + weights - SOFT: preferred personality attrs scoring the match
;                    among the eligible (never block a hire).
;
; THE LADDER (why some jobs carry req-skill and entry jobs do not):
;   clerk (entry, learns accountancy on the job) --tenure--> banker (req
;   accountancy competent). engineer (entry) --tenure--> industrialist (req
;   engineering competent). journalist (entry) --tenure--> editor (req literature
;   competent). University degree --> physician/surgeon (medicine competent),
;   solicitor (law competent). Secondary credential --> teacher/principal.
; Lower-class trades carry NO hard gates - the on-ramp must stay open.
;
; The working hours live in occupation_shifts.mc.
; ----------------------------------------------------------------------------

(define-table occupations
  (fields job class-floor business-type req-repute req-skill req-skill-band
          pref-trait1 pref-w1 pref-trait2 pref-w2)
  (defaults none none none none none none none 0 none 0)

  ;; --- Upper-class professions ---
  (record (job banker)
     (class-floor middle)
     (business-type bank-org)
     (req-repute respectable)
     (req-skill accountancy competent)
     (pref-trait1 industriousness 1.0)
     (pref-trait2 politeness 0.6))

  (record (job industrialist)
     (class-floor upper)
     (business-type factory-org)
     (req-repute respectable)
     (req-skill engineering competent)
     (pref-trait1 assertiveness 1.0)
     (pref-trait2 industriousness 0.8))

  ; landlord / proprietor: NO business-type - founding-only posts,
  ; skipped by the hiring match.
  (record (job landlord)
     (class-floor middle)
     (req-repute respectable)
     (pref-trait1 assertiveness 0.8)
     (pref-trait2 industriousness 0.6))

  (record (job merchant)
     (class-floor middle)
     (business-type shipping-agent)
     (pref-trait1 assertiveness 1.0)
     (pref-trait2 enthusiasm 0.6))

  (record (job proprietor)
     (class-floor middle)
     (pref-trait1 assertiveness 0.8)
     (pref-trait2 industriousness 0.8))

  (record (job solicitor)
     (class-floor middle)
     (business-type solicitor-firm)
     (req-repute respectable)
     (req-skill law competent)
     (pref-trait1 industriousness 1.0)
     (pref-trait2 openness 0.5))

  (record (job physician)
     (class-floor middle)
     (business-type hospital-org)
     (req-repute respectable)
     (req-skill medicine competent)
     (pref-trait1 compassion 0.8)
     (pref-trait2 industriousness 0.8))

  (record (job surgeon)
     (class-floor middle)
     (business-type hospital-org)
     (req-repute respectable)
     (req-skill medicine competent)
     (pref-trait1 industriousness 1.0)
     (pref-trait2 assertiveness 0.5))

  ; apothecary: a business-type, so entered by founding OR hired as a
  ; junior who learns medicine on the counter (no req-skill - the on-ramp).
  (record (job apothecary-job)
     (class-floor middle)
     (business-type apothecary-org)
     (req-repute respectable)
     (pref-trait1 industriousness 0.8))

  ; priest: irregular week (Sunday IS the working day) - see occupation_shifts.mc.
  (record (job priest)
     (class-floor middle)
     (business-type church-org)
     (req-repute respectable)
     (pref-trait1 politeness 0.8)
     (pref-trait2 compassion 0.8))

  (record (job principal)
     (class-floor middle)
     (business-type private-school)
     (req-repute respectable)
     (req-skill secondary-school-curriculum competent)
     (pref-trait1 politeness 0.8)
     (pref-trait2 industriousness 0.8))

  ; professor: the university don. Confers no domain - a don's competence is the
  ; degree they earned (minted at graduation), not a skill the post confers.
  (record (job professor)
     (class-floor upper)
     (business-type university)
     (req-repute respectable)
     (pref-trait1 openness 1.0)
     (pref-trait2 industriousness 0.6))

  ;; --- Middle-class professions ---
  ; editor: the senior newspaper post, reached by a journalist who has built the
  ; literature domain on the job.
  (record (job editor)
     (class-floor middle)
     (business-type newspaper-org)
     (req-repute respectable)
     (req-skill literature competent)
     (pref-trait1 openness 0.8)
     (pref-trait2 assertiveness 0.6))

  ; journalist: ENTRY to the literature domain (no req-skill - learns on the job).
  (record (job journalist)
     (class-floor middle)
     (business-type newspaper-org)
     (pref-trait1 openness 1.0)
     (pref-trait2 enthusiasm 0.6))

  (record (job printer)
     (class-floor middle)
     (business-type newspaper-org)
     (pref-trait1 industriousness 0.8))

  (record (job teacher)
     (class-floor middle)
     (business-type state-school)
     (req-repute respectable)
     (req-skill secondary-school-curriculum beginner)
     (pref-trait1 politeness 0.8)
     (pref-trait2 compassion 0.6))

  ; engineer: ENTRY to the engineering domain (the senior rung is industrialist,
  ; which requires engineering trained).
  (record (job engineer)
     (class-floor middle)
     (pref-trait1 industriousness 1.0)
     (pref-trait2 openness 0.5))

  ; clerk: ENTRY to accountancy (the senior rung is banker, which requires
  ; accountancy trained). Clerical work needs a respectable name.
  (record (job clerk)
     (class-floor middle)
     (req-repute respectable)
     (pref-trait1 industriousness 1.0)
     (pref-trait2 politeness 0.5))

  (record (job typist)
     (class-floor middle)
     (req-repute respectable)
     (pref-trait1 industriousness 0.8))

  (record (job house-agent)
     (class-floor middle)
     (business-type house-agency)
     (req-repute respectable)
     (pref-trait1 assertiveness 1.0)
     (pref-trait2 enthusiasm 0.6))

  ; librarian / curator: ENTRY to literature / history (no req-skill).
  (record (job librarian)
     (class-floor middle)
     (business-type library-org)
     (pref-trait1 openness 0.8)
     (pref-trait2 politeness 0.6))

  (record (job curator)
     (class-floor middle)
     (business-type museum-org)
     (pref-trait1 openness 0.8)
     (pref-trait2 politeness 0.6))

  ;; --- Lower-class trades + service (no hard gates - the on-ramp stays open) ---
  (record (job bartender)
     (class-floor lower)
     (business-type pub-org)
     (pref-trait1 enthusiasm 0.8))

  (record (job barber)
     (class-floor lower)
     (business-type barbershop-org)
     (pref-trait1 enthusiasm 0.6))

  (record (job cook)
     (class-floor lower)
     (pref-trait1 industriousness 0.6))

  (record (job farmer)
     (class-floor lower)
     (pref-trait1 industriousness 0.8))

  (record (job gardener)
     (class-floor lower)
     (pref-trait1 industriousness 0.6))

  (record (job maid)
     (class-floor lower)
     (pref-trait1 industriousness 0.6)
     (pref-trait2 politeness 0.5))

  ; nurse: a hospital runs round the clock - two shifts in occupation_shifts.mc;
  ; a hire is assigned one (day or night).
  (record (job nurse)
     (class-floor lower)
     (business-type hospital-org)
     (pref-trait1 compassion 1.0)
     (pref-trait2 industriousness 0.6))

  (record (job shop-clerk)
     (class-floor lower)
     (business-type grocer)
     (pref-trait1 enthusiasm 0.6)
     (pref-trait2 politeness 0.5))

  (record (job waiter)
     (class-floor lower)
     (business-type restaurant-org)
     (pref-trait1 politeness 0.6)
     (pref-trait2 enthusiasm 0.5))

  ; factory-worker: day AND night shifts - see occupation_shifts.mc.
  (record (job factory-worker)
     (class-floor lower)
     (business-type factory-org)
     (pref-trait1 industriousness 0.6))

  ; jockey: professional race rider, employed by a race-club. The annual
  ; horse-racing meet admits ONLY jockey-job roster entries as riders.
  (record (job jockey)
     (class-floor lower)
     (business-type race-club)
     (pref-trait1 assertiveness 0.6)))
