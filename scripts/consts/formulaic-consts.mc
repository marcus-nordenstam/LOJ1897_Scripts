; ----------------------------------------------------------------------------
; formulaic-consts.mc - where a (formulaic ..) message keeps what, for every func that reads one
; (funcs/talk.mc, funcs/speech.mc).
; ----------------------------------------------------------------------------

; Fields read out of a message (a test of its shape matches it positionally instead): field 0 is
; the name, 1 a (msg ..)'s first content, and of a (formulaic <category> ..) field 2 its key
; (greeting, player_talk, authority ..), field 3 its first payload, and an authority introduction's
; field 3 the kind of the office it introduces. A rider list, when anything rides, comes last.
(define-const k-msg-first-content-field 1)
(define-const k-formulaic-key-field 2)
(define-const k-formulaic-office-field 3)

; A self-introduction keeps its own-name in field 2 and the own-job it names with it in field 3; an
; own-name keeps the whole name in field 3, an own-job the post in field 2.
(define-const k-introduction-name-field 2)
(define-const k-introduction-job-field 3)
(define-const k-own-name-whole-field 3)
(define-const k-own-job-post-field 2)
