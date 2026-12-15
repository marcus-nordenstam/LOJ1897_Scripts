; ----------------------------------------------------------------------------
; businesses.mc - the name, premises and naming of each org kind, read by
; funcs/property-bootstrap.mc (free-premises-for, name-premises).
;
;   name           - the org's name.
;   org-kind       - the org kind, the key. There is no `shop` org: shops are BUILDINGS; the
;                    retail orgs (grocer / apothecary / bookseller / pawnbroker / antiques-shop)
;                    each seat in a shop building.
;   building       - the premises building kind; the for-sale register is scanned for a free
;                    one of this kind. An org kind not listed here takes an office.
;   names-building - yes: the org NAMES its premises after itself (the org's name goes into
;                    the building's address) - a pub, a factory, a hotel. no: the building's
;                    address names no place. A building name is durable - the first namer wins
;                    and a later tenant works at that name.
; ----------------------------------------------------------------------------

(define-table businesses
  (fields name org-kind building names-building)

  ;; --- Industrial / financial: each needs its own building ---
  (record [n St Revier Mill]      [k factory-org]         [k factory-building]            yes)
  (record [n Meridian Bank]       [k bank-org]            [k bank-building]               yes)
  (record [n the Christie Herald] [k newspaper-org]       [k newspaper-building]          yes)

  ;; --- Retail ORGS (a customer-facing shop with a counter); records in the back office.
  ;;     Each is a real org kind; all seat in a `shop` building (there is no `shop` org). ---
  (record [n Halliday "'s" Grocery]   [k grocer]          [k shop]               yes)
  (record [n Quill "'s" Apothecary]   [k apothecary-org]      [k shop]               yes)
  (record [n Thorne "'s" Books]       [k bookseller]      [k shop]               yes)
  (record [n Goldman "'s" Pledges]    [k pawnbroker]      [k shop]               yes)
  (record [n the Curiosity House] [k antiques-shop]   [k shop]               yes)
  (record [n Figaro "'s"]             [k barbershop-org]      [k barbershop-building]         yes)

  ;; --- Hospitality / leisure: their own premises ---
  (record [n the Esplanade Hotel] [k hotel-org]           [k hotel-building]              yes)
  (record [n the Copper Kettle]   [k restaurant-org]      [k restaurant-building]         yes)
  (record [n the Anchor]          [k pub-org]             [k pub-building]                yes)
  (record [n the Royal Theatre]   [k theatre-org]         [k theatre-building]            yes)

  ;; --- Professional / agency: a general office building where clients call ---
  (record [n Whitfield and Crane] [k solicitor-firm]  [k office]             yes)
  (record [n Saltcombe Estates]   [k house-agency]    [k office]             yes)
  (record [n Albion Assurance]    [k insurance-co]    [k office]             yes)
  (record [n Mariner Shipping]    [k shipping-agent]  [k office]             yes)

  ;; --- Clubs convene in their own clubhouse ---
  (record [n the Turf Club]       [k race-club]       [k athletic-clubhouse] yes)
  (record [n the Corinthian Club] [k athletic-club]   [k athletic-clubhouse] yes)
  (record [n the Albion Club]     [k social-club]     [k social-clubhouse]   yes)

  ;; --- Public (gov / edu): premises kind declared for completeness ---
  (record [n St Clement "'s" Church]  [k church-org]          [k church-building]             yes)
  (record [n St Mary "'s" Hospital]   [k hospital-org]        [k hospital-building]           yes)
  (record [n Christie Board School] [k state-school]  [k school]             yes)
  (record [n Greyfriars Academy]  [k private-school]  [k school]             yes)
  (record [n Port Christie College] [k university]    [k school]             yes)

  ;; --- Public civic / cultural venues ---
  (record [n the Carnegie Library] [k library-org]        [k library-building]            yes)
  (record [n the Christie Museum] [k museum-org]          [k museum-building]             yes)
  (record [n the Assembly Rooms]  [k meeting-hall-org]    [k theatre-building]            yes)
  (record [n Victoria Park]       [k sports-ground-org]   [k sports-ground-building]      yes)

  ;; --- Civic administration: registries and agencies, seated in general offices ---
  (record [n the Land Registry]   [k land-registry]   [k office]             yes)
  (record [n Companies House]     [k company-registry] [k office]            yes)

  ;; --- The estate and the household ---
  (record [n the Estate]          [k estate]          [k office]             no)
  (record [n the Household]       [k household]       [k office]             no))
