; ----------------------------------------------------------------------------
; The household's board (funcs/household.mc). bbk-member, on a household's public board, is who
; belongs to it, keyed by the member: his role is what he is to the house (head, spouse, child,
; lodger), his claim how strong his claim to cook for it is. bbk-cook is the member who cooks for it
; (thinks/household-cook-think.mc). bbk-home is the home it is, how a man who comes to live there
; finds it (household-at); it lasts while the household has a member, so the board empties, and the
; world lets the household go, when its last member has left it or died.
; ----------------------------------------------------------------------------

(bb-key bbk-member /(scope public) /(shape map) /(fields role claim) /(lifetime owner))
(bb-key bbk-cook /(scope public) /(shape single) /(lifetime host))
(bb-key bbk-home /(scope public) /(shape single) /(lifetime host) /(lasts-while bbk-member))
