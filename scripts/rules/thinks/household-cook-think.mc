; A grown member of a household takes on its cooking when nobody has, or when his claim on its board
; is the stronger (cook-claim): the board settles which member takes it on. Every member knows who
; cooks for his household, the member the board names. An upper-class household hires its cook.
(think household-cook
  (role ?household [k household] {@self member-of ?household}
    (and
      (try
        (belief {@self age-band [k youth|young-adult|middle-aged|mature|elderly]}
                    -{@self class-situation [k upper]}
          (when (cook-claim ?household))
          (effects (bb-public-write ?household bbk-cook @self))))
      (try
        (bind (bb-public-read ?household bbk-cook) ?cook)
        (when (substantial ?cook))
        (effects (maintain-belief {?household cook ?cook}))))))
