; A member keeps his claim to cook for his household current on its board (cook-claim-of): a
; daughter born into it holds hers once she knows herself a woman.
(think household-claim
  (role ?household [k household] {@self member-of ?household}
    (bind (bb-public-read-rec ?household bbk-member @self role) ?role)
    (when (and (substantial ?role)
               (neq (bb-public-read-rec ?household bbk-member @self claim) (cook-claim-of ?role))))
    (effects (bb-public-write-rec ?household bbk-member @self (/claim (cook-claim-of ?role))))))
