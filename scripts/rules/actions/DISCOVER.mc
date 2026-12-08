; ----------------------------------------------------------------------------
; DISCOVER ?thing - ?thing befalls @self: he comes on it where it lies, never having set out to find
; it (Merlin docs/plans/discover_plan.md). Nothing proposes it and it runs on no motor: its memory is
; minted born ended, at the spot it lay at. A sought find stays find-thing's success.
; ----------------------------------------------------------------------------

(action {@self DISCOVER ?thing}:?DISCOVER
  (flags unproposed happening)
  (belief-timeout 1 min)
  (tar @excl [k physical-object] @object))
