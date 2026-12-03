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
