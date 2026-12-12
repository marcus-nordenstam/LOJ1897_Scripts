; ----------------------------------------------------------------------------
; The keys an act writes on its performer's own board, read back by the act itself or by the task
; that proposed it: CREATE-ENTITY's and GIVE-BIRTH's bbk-created, CHRISTEN's bbk-name,
; INVENT-ALIAS's bbk-alias, the STACK acts' bbk-from-stack, WALK's bbk-closest, bbk-stalled and
; bbk-steer, and bbk-closing, which WALK writes on the go-to that sent it.
; ----------------------------------------------------------------------------
(bb-key bbk-created (/scope private) (/shape single))
(bb-key bbk-name (/scope private) (/shape single))
(bb-key bbk-alias (/scope private) (/shape single))
(bb-key bbk-from-stack (/scope private) (/shape single))
(bb-key bbk-closest (/scope private) (/shape single))
(bb-key bbk-stalled (/scope private) (/shape single))
(bb-key bbk-steer (/scope private) (/shape single))
(bb-key bbk-closing (/scope private) (/shape single))
