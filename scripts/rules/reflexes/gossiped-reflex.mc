; ----------------------------------------------------------------------------
; gossiped (reflex) - a friend @self told gossip, one line of it at least, hears no more from him for
; k-gossip-days (gossiped-lately, funcs/talk.mc). A telling that ended before a word was said counts for
; nothing.
; ----------------------------------------------------------------------------

(reflex {@self tell-gossip ?friend /past}:?tell-gossip
  (on ended)
  (belief {@self SAY (msg ?..) ?friend /succ /(caused-by ?tell-gossip)})
  (effects (bb-maintain ?friend bbk-gossiped ?tell-gossip (seconds k-gossip-days d))))
