; ----------------------------------------------------------------------------
; sounds.mc - the size of every sound the town makes. A sound has no asset to take a
; box from, so its kind declares one: its radius IS how far it carries, through walls or
; not. The engine hears it, and (in-earshot ..) judges who would, within that radius of
; where it was made.
; ----------------------------------------------------------------------------


(define-bounds speech (radius k-speech-earshot))

; A voice raised to shout to someone further off: a hail, and the answers to one.
(define-bounds shout (radius k-shouting-distance))

; The other sounds, each as far as it carries.
(define-bounds squeak (radius 3.0))
(define-bounds song (radius k-speech-earshot))
(define-bounds laugh (radius k-speech-earshot))
(define-bounds scream (radius 30.0))
(define-bounds rap (radius k-rap-earshot))
(define-bounds crash (radius 25.0))
(define-bounds boom (radius 300.0))

; A smell, as far as it is smelt.
(define-bounds cheese-smell (radius 1.0))
(define-bounds fart (radius 1.5))
