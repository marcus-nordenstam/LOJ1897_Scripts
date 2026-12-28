; ----------------------------------------------------------------------------
; count-orgs-isa - the town's live org census, read straight off the incorporation
; documents (no @gm registry attr). Scans every articles-of-incorporation and counts
; the ones whose org-kind cell is-a ?kind, returning the tally. A closed org's AOC is
; destroyed at wind-up, so the scan is self-pruning: it counts only live orgs.
;
;
;   (count-orgs-isa K)  - how many live orgs is-a K.
; ----------------------------------------------------------------------------

(define-func count-orgs-isa (?kind)
  (bind ?n 0)
  (for-each ?art (env-entities articles-of-incorporation)
    (doc-table-match (attr ?art writing) articles-doc-table /(org-kind ?coi-kind))
    (if (is-a ?coi-kind ?kind) (then (+= ?n 1))))
  ?n)

; articles-premises / articles-register - the premises and the book an org's articles name,
; found in the world: the premises by the workplace address, a building or a unit - the book as the one of the register kind carrying the org's name there.
; @nothing when none stands.
(define-func articles-premises (?art)
  (bind ?found @nothing)
  (doc-table-match (attr ?art writing) articles-doc-table /(workplace ?ap-addr))
  (premises-at ?ap-addr))

; ----------------------------------------------------------------------------
; headless-charter - the first charter of ?kind that no owner has been entered on, or @nothing.
;
; Returns @nothing rather than @fail on a miss: a `:`-bind of @fail ABORTS the rest of the
; sequence, and a founder scanning the config table for a post he could take must be free to
; try the next row. Gate the answer with (substantial ...).
; ----------------------------------------------------------------------------

(define-func headless-charter (?kind)
  (bind ?found @nothing)
  (for-each ?art (env-entities articles-of-incorporation)
    (doc-table-match (attr ?art writing) articles-doc-table /(org-kind ?hc-kind) /(owners ?hc-owners))
    (if (and (is-a ?hc-kind ?kind) (nothing ?hc-owners))
      (then
        (bind ?found ?art)
        (break))))
  ?found)

; premises-at ?address - the business's unit or the building that stands at that address, or @nothing.
; The world's answer, not a mind's: for the town's own services and the acts that file and
; re-point its records.
(define-func premises-at (?address)
  (bind ?found @nothing)
  (for-each ?premises-kind [commercial-unit building]
    (if (unsubstantial ?found)
      (then
        (for-each ?place (env-entities ?premises-kind)
          (if (= (address-household (attr ?place address)) (address-household ?address))
            (then
              (bind ?found ?place)
              (break)))))))
  ?found)
