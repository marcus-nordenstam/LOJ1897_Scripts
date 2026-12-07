; talk-invariant F7 - a line is replied to once: judged as a reply ends, against the log of the talk the
; line was said in. "And you?" said after the answer to "What is new?" (asks-back) is a reply to it too
; and not counted twice (tasks/respond-task.mc).

(define-func replies-logged (?line)
  (bind 0 ?replies)
  (bind (said-in ?line) ?talk)
  (if (substantial ?talk)
      (then
        (for-each ?logged (bb-public-read-keys ?talk bbk-line)
          (if (and (eq ?logged.subject @self) (eq (replied-line ?logged) ?line)
                   (not (asks-back ?logged)))
              (then (bind (+ ?replies 1) ?replies))))))
  ?replies)

(define-func line-replied-to (?msg)
  (cond (case (or (matches ?msg (msg ?..)) (matches ?msg (qs ?..)) (matches ?msg (formulaic ?..)))
              (replied-to ?msg))
        (else @nothing)))

(audit audit-reply-twice
  (lint-waive say-search)
  (on-end {@self SAY ?msg ?audience}:?SAY)
  (bind (line-replied-to ?msg) ?line)
  (when (and (is-belief ?line) (> (replies-logged ?line) 1)))
  (effects
    (bind (replies-logged ?line) ?replies)
    (debug-print "talk-invariant F7 REPLY-TWICE: @self has replied ?replies times to ?line, the last ?msg")
    (expect @false "talk-invariant F7 REPLY-TWICE: a man replied twice to one line")))
