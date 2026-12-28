; ----------------------------------------------------------------------------
; The talk's boards (funcs/talk.mc). bbk-roster, on a talk's public board, is who is on it, keyed
; by the man: his standing is in, for he is on it only once he holds his part in the talk. bbk-line, on a talk's public board, is its LOG: one record per
; line said in it, keyed by the line (the abs SAY), in the order said; the line it replies to rides
; on its message (the reply-to rider). The log stands while a man is on the roster or a hail stands, and
; the talk goes with it. The man a line was said to writes on its record what he
; makes of it, and nobody else reads that: reply, owed from the moment he hears a line whose kind
; asks for one until he has replied, and unsaid, the then, there, he, she or it its talk has not
; said yet, or identity for a man he must first ask which one he is. A record with either set is live: it is
; never the one dropped when the log is full. bbk-hail, on a talk's public board, is a hail made in that talk, keyed by the man
; hailed: its hailer, the opening he hailed with, and its state - hailed from the instant the hailer's
; opening is said, taken or turned-down once the man hailed has answered - until the hailer's hail is
; over and he clears it. bbk-awaited, on a line said to him, is his own: the man a line that waits on identity waits for.
; ----------------------------------------------------------------------------

(bb-key bbk-roster /(scope public) /(shape map) /(fields standing) /(lifetime owner))
(bb-key bbk-line /(scope public) /(shape sequence) /(fields reply unsaid) /(live reply unsaid) /(bound 32)
        /(lifetime host) /(lasts-while bbk-roster bbk-hail))
(bb-key bbk-awaited /(scope private) /(shape single))
(bb-key bbk-hail /(scope public) /(shape map) /(fields hailer state line) /(lifetime owner))
