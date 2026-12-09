; The aimed gauntlet: an act done to a man, seen by him. An observable act whose target is a man who
; can see its actor as it begins is put on his own board (bbk-aimed-at), so he looks at its actor then
; and as it ends - whatever else he is doing, presented or not, on either clock. Its laws:
;   - the man it is aimed at sees it begin, whatever the timing of his own looks;
;   - what he believes of it ends as it ends, with its outcome - nothing he saw outlives the act;
;   - an onlooker it is not aimed at is told nothing: what he sees of it is his own looking, and
;     whatever he does see ends as it ends too.
; The act is the flirt, the one the corpus's own drivers aim at a man from seeded state alone: in each
; of two homes far apart a suitor fancies the woman under his roof, and a lodger lives with them.
; Seeds state only; the validate func reads.

(include "talk/talk.mc")

; (aimed-court ?suitor ?beloved) - ?suitor counts ?beloved a friend and fancies her.
(define-func aimed-court (?suitor ?beloved)
  (enter-mind ?suitor)
  (observe ?beloved): ?ac-beloved
  (debug-befriend ?ac-beloved)
  (feel-stance ?ac-beloved [k attraction] 2.5)
  (exit-mind))

(define-func aimed-startup ()
  (seed_property)
  (talk-first-home): ?home
  (talk-far-home ?home): ?far-home
  (make-human ?home [k lower] [k male]): ?suitor
  (setup-cast suitor ?suitor)
  (make-human ?home [k lower] [k female]): ?beloved
  (setup-cast beloved ?beloved)
  (make-human ?home [k lower] [k male]): ?lodger
  (setup-cast lodger ?lodger)
  (make-human ?far-home [k lower] [k male]): ?suitor-u
  (setup-cast suitor-u ?suitor-u)
  (make-human ?far-home [k lower] [k female]): ?beloved-u
  (setup-cast beloved-u ?beloved-u)
  (make-human ?far-home [k lower] [k male]): ?lodger-u
  (setup-cast lodger-u ?lodger-u)
  (initialize-minds)
  (talk-household ?home)
  (talk-household ?far-home)
  (aimed-court ?suitor ?beloved)
  (aimed-court ?suitor-u ?beloved-u))

; (aimed-laws ?suitor ?beloved ?lodger) - the laws of one home.
(define-func aimed-laws (?suitor ?beloved ?lodger)
  (enter-mind ?suitor)
  (bind (substantial (any {@self flirt ? ? /pres})) ?flirting)
  (exit-mind)
  (bind (> (acts ?suitor flirt started) 0) ?flirted)
  (bind (> (acts ?suitor flirt succ) 0) ?flirt-done)
  (expect ?flirted "aimed: he never flirted")
  ; The man it is aimed at sees it begin.
  (enter-mind ?beloved)
  (bind (debug-to-mind ?suitor) ?her-suitor)
  (expect (substantial (any {?her-suitor flirt @self /ever})) "aimed: she never saw his flirt")
  (expect (substantial (any {?her-suitor fancy @self /likely})) "aimed: she does not take him to fancy her")
  ; Nothing she saw outlives it: running in her mind only while it runs, ended with its outcome.
  (expect (or ?flirting (none {?her-suitor flirt @self /pres})) "aimed: she still sees a flirt he ended")
  (expect (or (not ?flirt-done) (substantial (any {?her-suitor flirt @self /succ /ever})))
          "aimed: she did not see his flirt succeed")
  (exit-mind)
  ; An onlooker is told nothing; what he saw of it, he saw end.
  (enter-mind ?lodger)
  (bind (debug-to-mind ?suitor) ?lodgers-suitor)
  (bind (debug-to-mind ?beloved) ?lodgers-beloved)
  (expect (or ?flirting (none {?lodgers-suitor flirt ?lodgers-beloved /pres})) "aimed: the lodger still sees a flirt he ended")
  (exit-mind))

(define-func aimed-validate ()
  (aimed-laws (setup-cast suitor) (setup-cast beloved) (setup-cast lodger))
  (aimed-laws (setup-cast suitor-u) (setup-cast beloved-u) (setup-cast lodger-u)))
