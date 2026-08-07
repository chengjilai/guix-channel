;;; dwl with Meta+Q → foot (the user's preferred terminal keybind).
;;; dwl is configurable via config.def.h; this package inherits the Guix
;;; dwl recipe and adds one keybinding line, built once and cached in the
;;; store like any other Guix package.

(define-module (dwl-metaq)
  #:use-module (guix packages)
  #:use-module (guix utils)
  #:use-module (guix gexp)
  #:use-module (gnu packages window-management)) ; dwl

(define-public dwl-metaq
  (package
    (inherit dwl)
    (name "dwl-metaq")
    (arguments
     (substitute-keyword-arguments (package-arguments dwl)
       ((#:phases phases)
        #~(modify-phases #$phases
            (add-after 'unpack 'patch-meta-q
              (lambda _
                ;; Add:  MODKEY + q → spawn termcmd (foot)
                ;; (MODKEY+Shift+q stays bound to quit in dwl's defaults)
                (substitute* "config.def.h"
                  (("\t\\{ MODKEY\\|WLR_MODIFIER_SHIFT, XKB_KEY_Return,      spawn,            \\{ \\.v = termcmd \\} \\},")
                   "\t{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_Return,      spawn,            {.v = termcmd} },\n\t{ MODKEY,                    XKB_KEY_q,           spawn,            {.v = termcmd} },"))))))))))
