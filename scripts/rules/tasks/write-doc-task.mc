; ----------------------------------------------------------------------------
; write-doc ?doc ?sentence - go to a document and WRITE on it. The write twin of
; read-doc, and the same division of labour: getting there is the TASK's job, penning
; is WRITE's.
;
; A document is written WHERE IT LIES. Co-presence is the room, not the hand - a
; letter made on the desk is written at the desk - so a man who has wandered off
; between making it and penning it walks back, and a doc-table already in his hand has no
; room to walk to.
;
; EVERY task that pens something proposes THIS, never WRITE directly. WRITE asserts
; co-presence with a (check ..), so a task that proposes it from across town does not
; get a wrong letter, it gets an aborted run. That was invisible while every act took
; a minute and nobody could get anywhere in between.
; ----------------------------------------------------------------------------

(task {@self write-doc ?doc ?sentence}:?write-doc
  (belief-timeout 1 h)
  (tar [k document] @object)
  (and
    (try
      ; AT HAND is held OR in the room: a doc-table in the hand has no space to walk to.
      (belief (not (spatial ?doc held-by @self))
                  (not (stands [k reach] ?doc))
                  (substantial (spatial ?doc space))
        (effects (maintain-proposal {@self go-to ?doc [k reach]}))))
    (try
      (belief (or (spatial ?doc held-by @self)
                      (spatial @self can-reach ?doc /env))
                  -{@self WRITE ?doc ? /succ /caused_by ?write-doc}
        (bind (formulate-utterance ?sentence (letter-reader ?sentence) @nothing) ?vetted)
        (bind (vetted-line ?vetted) ?writing)
        (when (substantial ?writing))
        (effects (maintain-proposal {@self WRITE ?doc ?writing} [/cost (vetted-cost ?vetted)]))))
    ; The sentence is a composed msg, freshly built at each fire, so the done-test
    ; wildcards it and leans on /caused_by to scope the record to THIS activation.
    (try
      (belief {@self WRITE ?doc ? /succ /caused_by ?write-doc}
        (effects (set-outcome ?write-doc /succ))))))
