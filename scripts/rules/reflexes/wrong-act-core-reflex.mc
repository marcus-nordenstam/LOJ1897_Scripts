; ----------------------------------------------------------------------------
; wrong-act-core - a wrong act @self did, or that was done to him, he never forgets, nor what led to
; it: it and its causes become core memories.
; ----------------------------------------------------------------------------

(reflex {?agent (construed-labels wrong-act) ?patient /ever}:?wrong-act
  (belief (or (eq ?agent @self) (eq ?patient @self)))
  (effects (make-core-memory ?wrong-act)))
