; ----------------------------------------------------------------------------
; read-the-talk - the moment @self takes his part in a talk he reads the situation afresh: the strangers
; in it whom getting to know costs him nothing (thinks/read-the-room-think.mc, read-the-room), so a
; stranger who speaks to him is one he may ask his name at once, not at his next reading of the room.
; ----------------------------------------------------------------------------

(think read-the-talk
  (role ?talk {?talk participant @self}
    (effects (read-the-room))))
