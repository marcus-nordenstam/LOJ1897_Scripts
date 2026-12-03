; ----------------------------------------------------------------------------
; take-applications ?stack - the office post round: the recruiting officer lifts the next
; unread application off ?stack into his hand. He does not read it here - recruit-staff reads
; the doc-table in hand. A doc-table already read is spent: one in his hand is destroyed before the next
; is lifted, one met on the pile is destroyed as he goes round. A man has two hands, so the
; round brings in one doc-table; recruit-staff sends him back for the next once it is read.
; ----------------------------------------------------------------------------

(task {@self take-applications ?stack}:?take-applications
  (belief-timeout 2 h)
  (aspect labour)
  (tar @excl [k stack] @object)
  (and
    (try
      (role ?spent [k application] (spatial ?spent held-by @self)
                                   {@self READ ?spent /succ}
        (effects (maintain-proposal {@self DESTROY-ENTITY ?spent}))))
    (try
      (role -?application [k application] (spatial ?application held-by @self) {@self READ ?application /succ})
      (belief -{@self stack-browse ?stack ? /succ /caused_by ?take-applications}
        (effects
          (maintain-proposal
            {@self stack-browse ?stack
              '(if (is-a .?item [k application])
                   (then (if -{@self READ .?item /succ}
                             (then (bb-write .?stack-browse bbk-keep @true))
                             (else (maintain-proposal {@self DESTROY-ENTITY .?item})))))}))))
    (try
      (belief {@self stack-browse ?stack ? /succ /caused_by ?take-applications}
        (effects (set-outcome ?take-applications /succ))))))
