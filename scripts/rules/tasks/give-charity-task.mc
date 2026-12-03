; ----------------------------------------------------------------------------
; give-charity ?venue - give alms at the church (GIVE-ALMS); its running requirement takes him there and
; holds him within it while it runs.
; ----------------------------------------------------------------------------

(task {@self give-charity ?venue}:?give-charity
  (exclusive-group pursuit)
  (belief-timeout 30 min)
  (tar [k church-building] @object)
  (running-requirements (inside ?venue))
  (and
    (try
      (effects (maintain-proposal {@self GIVE-ALMS ?venue})))
    (try
      (belief {@self GIVE-ALMS ?venue /succ /caused_by ?give-charity}
        (effects (set-outcome ?give-charity /succ))))))
