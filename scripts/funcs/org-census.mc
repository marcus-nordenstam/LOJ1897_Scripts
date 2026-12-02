; ----------------------------------------------------------------------------
; count-orgs-isa - the town's live org census, read straight off the incorporation
; documents (no @gm registry attr). Scans every articles-of-incorporation and counts
; the ones whose org-kind cell is-a ?kind, returning the tally. A closed org's AOC is
; destroyed at wind-up, so the scan is self-pruning: it counts only live orgs.
;
;
;   (count-orgs-isa [k org K])  - how many live orgs is-a K.
; ----------------------------------------------------------------------------

(define-func count-orgs-isa (?kind)
  (bind 0 ?n)
  (for-each ?art (env-entities [k articles-of-incorporation])
    (doc-table-match (attr ?art writing) articles_doc_table [/org-kind ?coi-kind])
    (if (is-a ?coi-kind ?kind) (then (+= ?n 1))))
  ?n)

; articles-premises / articles-register - the premises and the book an org's articles name,
; found in the world: the premises by the workplace address - the building at it, or its one unit
; when it has one - the book as the one of the register kind carrying the org's name there.
; @nothing when none stands.
(define-func articles-premises (?art)
  (bind @nothing ?found)
  (doc-table-match (attr ?art writing) articles_doc_table [/workplace ?ap-addr])
  (building-at (address-premises ?ap-addr)): ?ap-bldg
  (flip (substantial ?ap-bldg) (premises-place ?ap-bldg) @nothing))

; ----------------------------------------------------------------------------
; headless-charter - the first charter of ?kind that no owner has been entered on, or @nothing.
;
; Returns @nothing rather than @fail on a miss: a `:`-bind of @fail ABORTS the rest of the
; sequence, and a founder scanning the config table for a post he could take must be free to
; try the next row. Gate the answer with (substantial ...).
; ----------------------------------------------------------------------------

(define-func headless-charter (?kind)
  (bind @nothing ?found)
  (for-each ?art (env-entities [k articles-of-incorporation])
    (doc-table-match (attr ?art writing) articles_doc_table [/org-kind ?hc-kind] [/owners ?hc-owners])
    (if (and (is-a ?hc-kind ?kind) (nothing ?hc-owners))
      (then
        (bind ?art ?found)
        (break))))
  ?found)

; building-at ?address - the building that stands at that premises address, or @nothing.
; The world's answer, not a mind's: for the town's own services and the acts that file and
; re-point its records.
(define-func building-at (?address)
  (bind @nothing ?found)
  (for-each ?b (env-entities [k building])
    (if (= (address-premises (attr ?b address)) (address-premises ?address))
      (then
        (bind ?b ?found)
        (break))))
  ?found)
