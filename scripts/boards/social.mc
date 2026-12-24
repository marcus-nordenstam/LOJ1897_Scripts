; ----------------------------------------------------------------------------
; The social boards: @self's last reading of the room, on his own board (thinks/read-the-room-think.mc).
; bbk-room-read holds each social activity he read it in and when; bbk-room-stranger the strangers worth
; getting to know and bbk-room-fancy those in his talk he fancies, each a record per man found and when
; he was first found.
; ----------------------------------------------------------------------------

(bb-key bbk-room-read /(scope private) /(shape map) /(fields at))
(bb-key bbk-room-stranger /(scope private) /(shape map) /(fields at))
(bb-key bbk-room-fancy /(scope private) /(shape map) /(fields at))
