; ----------------------------------------------------------------------------
; doc-tables - the DOC-TABLES a document is written as: a table with no records, whose fields
; are the rows every paper of that doc-table carries. Written by (table-msg <doc_table> ..),
; read by (doc-table-match <paper> <doc_table> ..).
; ----------------------------------------------------------------------------

(define-table job_posting_doc_table
  (fields job-kind org-name job-id apply-at))

(define-table application_doc_table
  (fields applicant home job-kind org-name job-id date))

(define-table offer_letter_doc_table
  (fields applicant job-kind org-name job-id level salary shift))

(define-table rejection_letter_doc_table
  (fields applicant job-kind org-name job-id))

(define-table invitation_letter_doc_table
  (fields occasion-kind host venue held-on))


; A building's TITLE DEED, filed on the land registry's stack. Its owners are entries: a
; transfer strikes the current ones out and writes the new one under them, so the page is the
; building's whole history and the unstruck entries are who owns it now. is-org says whether
; the owner named is an organisation or a person.
(define-table title_deed_doc_table
  (fields building (owners owner is-org struck)))

; An org's ARTICLES OF INCORPORATION, filed at the company registry. The register cell is the
; KIND of book the org keeps; the book itself carries the org's name. Its owners are entries,
; as on a deed.
(define-table articles_doc_table
  (fields org-kind org-name workplace register (owners owner is-org struck)))

; A steamer company's TICKET: one passage, for the man named, to the port named, on the day it sails.
(define-table ferry_ticket_doc_table
  (fields passenger destination sailing))

; A magistrate's WARRANT of arrest, granted on a sworn complaint: the man to be arrested for the murder of the dead
; man, and the day it was issued.
(define-table arrest_warrant_doc_table
  (fields accused victim issued))
