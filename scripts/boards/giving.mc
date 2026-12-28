; ----------------------------------------------------------------------------
; The keys of an exchange (funcs/exchange.mc). bbk-offer, on an exchange's public board, is the offer
; made in it, keyed by the man offered: its giver, the thing he holds out, the line he offered it with,
; and its state - offered from the instant the giver makes it, taken or turned-down once the man
; offered has answered - and gone with the give or the payment it was made for. bbk-exchange, on the give
; act's own board, is the exchange it made; bbk-offered, bbk-reply and bbk-received, on the receive
; act's own board, the thing it takes, the response it gives, and that the handover is done.
; ----------------------------------------------------------------------------
(bb-key bbk-offer /(scope public) /(shape map) /(fields giver thing state line) /(lifetime owner))
(bb-key bbk-exchange /(scope private) /(shape single))
(bb-key bbk-offered /(scope private) /(shape single))
(bb-key bbk-reply /(scope private) /(shape single))
(bb-key bbk-received /(scope private) /(shape single))
