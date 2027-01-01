; talk-invariant F7 - a line is replied to once: judged as a reply ends, against the log of the talk the
; line was said in. "And you?" said after the answer to "What is new?" (asks-back) is a reply to it too
; and not counted twice (tasks/respond-task.mc).

(define-func (replies-logged ?line)
  (bind ?replies 0)
  (bind ?talk (said-in ?line))
  (if (substantial ?talk)
      (then
        (for-each ?logged (bb-public-read-keys ?talk bbk-line)
          (if (and (eq ?logged.subject @self) (eq (replied-line ?logged) ?line)
                   (not (asks-back ?logged)))
              (then (bind ?replies (+ ?replies 1)))))))
  ?replies)

(define-func (line-replied-to ?msg)
  (cond (case (or (matches ?msg (msg ?..)) (matches ?msg (qs ?..)) (matches ?msg (formulaic ?..)))
              (replied-to ?msg))
        (else @nothing)))

(audit audit-reply-twice
  (lint-waive say-search)
  (on-end {@self SAY ?msg ?audience}:?SAY)
  (bind ?line (line-replied-to ?msg))
  (belief (is-belief ?line) (> (replies-logged ?line) 1))
  (effects
    (bind ?replies (replies-logged ?line))
    (debug-print "talk-invariant F7 REPLY-TWICE: @self has replied ?replies times to ?line, the last ?msg")
    (expect @false "talk-invariant F7 REPLY-TWICE: a man replied twice to one line")))
