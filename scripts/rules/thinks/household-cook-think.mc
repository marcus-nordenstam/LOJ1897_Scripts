; A grown member of a household cooks for it when nobody does, or when his claim on its board is
; the stronger (cook-claim); its board names the cook, and the household reads it there. An upper-class
; household hires its cook.
(think household-cook
  (belief {@self age-band [k youth|young-adult|middle-aged|mature|elderly]}
              -{@self class-situation [k upper]}
    (role ?household [k household] {@self member-of ?household}
      (when (cook-claim ?household))
      (effects (bb-public-write ?household bbk-cook @self)))))
