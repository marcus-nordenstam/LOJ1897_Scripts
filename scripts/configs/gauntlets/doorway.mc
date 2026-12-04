; ----------------------------------------------------------------------------
; doorway - a man seen through an open front door: the watcher stands in the street before his
; neighbour's open door, the resident just inside it with an almanac in his hand. Seeing him
; through the doorway, the watcher knows the unit he stands in and what he holds, and where. Every
; errand that would take either man from the door - out of the house or down the street - is inhibited,
; and getting acquainted, which would bring the watcher in to him: the laws read what the look through
; the doorway taught him. The funcs are written once here; doorway-jump.mc runs them.
; ----------------------------------------------------------------------------

(include "gauntlet-helpers.mc")

(define-func doorway-startup ()
  (seed_property)
  (spatial (head (env-entities [k pub-building])) space /env): ?town
  (movement-nth-home ?town 0): ?resident-home
  (make-human ?resident-home [k lower] [k male]): ?resident
  (cast resident ?resident)
  (movement-open-doors ?resident-home)
  (spatial (spatial ?resident-home building /env) space /env): ?street
  (movement-stand-inside-door ?resident ?resident-home ?street)
  (movement-hand-book ?resident)
  (movement-nth-home ?town 1): ?watcher-home
  (make-human ?watcher-home [k lower] [k male]): ?watcher
  (cast watcher ?watcher)
  (movement-stand-before-door ?watcher ?resident-home ?street)
  (initialize-minds))

(define-func doorway-validate ()
  (cast resident): ?resident
  (cast watcher): ?watcher
  (enter-mind ?watcher)
  (bind (debug-to-mind ?resident) ?watched)
  (expect (substantial (spatial ?watched unit))
          "watcher: saw the resident through the doorway, but not the unit he stands in")
  (expect (substantial (movement-right-hand-holds ?watched))
          "watcher: saw the resident through the doorway, but not the almanac in his hand")
  (expect (< (distance (movement-right-hand-holds ?watched) (spatial ?watched right-hand)) 1.0)
          "watcher: saw the almanac in the resident's hand, but not where it is")
  (exit-mind))

(define-func movement-open-doors (?place)
  (for-each ?door (spatial ?place exits /env)
    (if (is-a ?door [k door])
        (then (set-attr ?door opening-status [k ajar])
              (set-attr ?door open-amount 1.0)))))

; ?man stands in the room ?place's front door opens into from ?street, as near the door as he can.
(define-func movement-stand-inside-door (?man ?place ?street)
  (movement-street-door ?place ?street): ?door
  (relocate ?man (find-spot ?man [/on_floor_of (spatial ?door beyond ?street /env)] [/near ?door])))
