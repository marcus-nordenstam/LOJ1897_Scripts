; ----------------------------------------------------------------------------
; The social boards: @self's last reading of the room, on his own board (thinks/read-the-room-think.mc).
; bbk-room-read holds each social activity he read it in and when; bbk-room-stranger the strangers worth
; getting to know and bbk-room-fancy those in his talk he fancies, each a record per man found and when
; he was first found. bbk-room-friend holds the friends about him he may talk with
; (thinks/notice-friend-think.mc), each since he was noticed. bbk-house-present holds everyone he
; believed in the house he was in when he last took stock of it (thinks/read-the-house-think.mc).
; ----------------------------------------------------------------------------

(bb-key bbk-room-read /(scope private) /(shape map) /(fields at))
(bb-key bbk-room-stranger /(scope private) /(shape map) /(fields at))
(bb-key bbk-room-fancy /(scope private) /(shape map) /(fields at))
(bb-key bbk-room-friend /(scope private) /(shape map) /(fields at))
(bb-key bbk-house-present /(scope private) /(shape map) /(fields at))

; What @self tried with a man, held on that man for a day: bbk-hailed-in-vain the last hail of him that
; failed (reflexes/hailed-in-vain-reflex.mc), bbk-acquaint-tried the last get-acquainted with him that
; ended (reflexes/acquaint-tried-reflex.mc), bbk-gossiped the last telling of gossip to him
; (reflexes/gossiped-reflex.mc).
(bb-key bbk-hailed-in-vain /(scope private) /(shape single))
(bb-key bbk-acquaint-tried /(scope private) /(shape single))
(bb-key bbk-gossiped /(scope private) /(shape single))
