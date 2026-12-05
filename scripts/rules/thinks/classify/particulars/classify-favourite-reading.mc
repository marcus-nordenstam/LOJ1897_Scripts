; ----------------------------------------------------------------------------
; classify-favourite-reading - the kind of book @self holds the warmest, once one is warm enough
; to be liked; none until then.
; ----------------------------------------------------------------------------

(think classify-favourite-reading
  (belief {@self like|adore|dislike|detest [k sermon-book|romance-novel|adventure-novel|detective-novel|scientific-romance|penny-dreadful|poetry-book|almanac]}
    (effects
      (mint-argmax {@self favourite} k-favourite-warmth-min @nothing
        [k sermon-book]        (stance [k sermon-book] [k warmth])
        [k romance-novel]      (stance [k romance-novel] [k warmth])
        [k adventure-novel]    (stance [k adventure-novel] [k warmth])
        [k detective-novel]    (stance [k detective-novel] [k warmth])
        [k scientific-romance] (stance [k scientific-romance] [k warmth])
        [k penny-dreadful]     (stance [k penny-dreadful] [k warmth])
        [k poetry-book]        (stance [k poetry-book] [k warmth])
        [k almanac]            (stance [k almanac] [k warmth])))))
