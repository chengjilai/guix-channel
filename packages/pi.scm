;;; pi — the coding agent CLI, packaged from a pre-bundled node_modules tree.
;;;
;;; pi is an npm app with a large dependency tree; instead of declaring every
;;; node package (impractical), we bundle the npm-installed tree once and ship
;;; it as a tarball. node comes from Guix.

(define-module (pi)
  #:use-module (guix packages)
  #:use-module (guix gexp)
  #:use-module (guix build-system trivial)
  #:use-module (guix licenses)
  #:use-module (gnu packages node))

(define-public pi
  (package
    (name "pi")
    (version "0.84.1")
    (source
     (local-file (string-append (dirname (current-filename))
                                "/../files/pi-bundle-" version ".tar.gz")
                 "pi-bundle.tar.gz"))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (let ((out (assoc-ref %outputs "out")))
            (mkdir-p (string-append out "/lib/pi"))
            (invoke "tar" "xzf" #$source "-C" (string-append out "/lib/pi"))
            (mkdir-p (string-append out "/bin"))
            (call-with-output-file (string-append out "/bin/pi")
              (lambda (port)
                (format port
                        "#!~a
require('~a/lib/pi/node_modules/@earendil-works/pi-coding-agent/dist/cli.js');
"
                        #$(file-append node "/bin/node")
                        out)))
            (chmod (string-append out "/bin/pi") #o755)))))
    (inputs (list node))
    (home-page "https://earendil.dev/pi")
    (synopsis "Coding agent CLI")
    (description
     "pi is a coding agent CLI with read, bash, edit and write tools and
session management. This package ships a pre-bundled node_modules tree; the
Node.js runtime comes from Guix.")
    (license expat)))
