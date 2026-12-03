; Asked by him, she holds herself betrothed to him, once: the proposal she heard is what she decides on.
(think fiancee-reciprocate
  (lint-waive say-search)
  (belief -{@self spouse ?}
              -{@self fiancee ?}
    (role ?p {?p SAY (msg ? {@i fiancee @you}) @self /past}
             -{@self fiancee ?p /ever}
      (effects (begin-belief {@self fiancee ?p})))))
