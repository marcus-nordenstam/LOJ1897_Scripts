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
  (record [n St Revier Mill]      factory-org         factory-building            yes)
  (record [n Meridian Bank]       bank-org            bank-building               yes)
  (record [n the Christie Herald] newspaper-org       newspaper-building          yes)

  ;; --- Retail ORGS (a customer-facing shop with a counter); records in the back office.
  ;;     Each is a real org kind; all seat in a `shop` building (there is no `shop` org). ---
  (record [n Halliday "'s" Grocery]   grocer          shop               yes)
  (record [n Quill "'s" Apothecary]   apothecary-org      shop               yes)
  (record [n Thorne "'s" Books]       bookseller      shop               yes)
  (record [n Goldman "'s" Pledges]    pawnbroker      shop               yes)
  (record [n the Curiosity House] antiques-shop   shop               yes)
  (record [n Figaro "'s"]             barbershop-org      barbershop-building         yes)

  ;; --- Hospitality / leisure: their own premises ---
  (record [n the Esplanade Hotel] hotel-org           hotel-building              yes)
  (record [n the Copper Kettle]   restaurant-org      restaurant-building         yes)
  (record [n the Anchor]          pub-org             pub-building                yes)
  (record [n the Royal Theatre]   theatre-org         theatre-building            yes)

  ;; --- Professional / agency: a general office building where clients call ---
  (record [n Whitfield and Crane] solicitor-firm  office             yes)
  (record [n Saltcombe Estates]   house-agency    office             yes)
  (record [n Albion Assurance]    insurance-co    office             yes)
  (record [n Mariner Shipping]    shipping-agent  office             yes)

  ;; --- Clubs convene in their own clubhouse ---
  (record [n the Turf Club]       race-club       athletic-clubhouse yes)
  (record [n the Corinthian Club] athletic-club   athletic-clubhouse yes)
  (record [n the Albion Club]     social-club     social-clubhouse   yes)

  ;; --- Public (gov / edu): premises kind declared for completeness ---
  (record [n St Clement "'s" Church]  church-org          church-building             yes)
  (record [n St Mary "'s" Hospital]   hospital-org        hospital-building           yes)
  (record [n Christie Board School] state-school  school             yes)
  (record [n Greyfriars Academy]  private-school  school             yes)
  (record [n Port Christie College] university    school             yes)

  ;; --- Public civic / cultural venues ---
  (record [n the Carnegie Library] library-org        library-building            yes)
  (record [n the Christie Museum] museum-org          museum-building             yes)
  (record [n the Assembly Rooms]  meeting-hall-org    theatre-building            yes)
  (record [n Victoria Park]       sports-ground-org   sports-ground-building      yes)

  ;; --- Civic administration: registries and agencies, seated in general offices ---
  (record [n the Land Registry]   land-registry   office             yes)
  (record [n Companies House]     company-registry office            yes)

  ;; --- The estate and the household ---
  (record [n the Estate]          estate          office             no)
  (record [n the Household]       household       office             no))
