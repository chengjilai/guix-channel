;;; pi — the coding agent CLI, packaged from a pre-bundled node_modules tree.
;;;
;;; pi is an npm app with a large dependency tree; instead of declaring every
;;; node package (impractical), we bundle the npm-installed tree once and ship
;;; it as a tarball in this channel. Node.js comes from Guix.

(define-module (pi)
  #:use-module (guix packages)
  #:use-module (guix gexp)
  #:use-module (guix build-system trivial)
  #:use-module (guix licenses)
  #:use-module (gnu packages node)
  #:use-module (gnu packages base)        ; tar
  #:use-module (gnu packages compression)) ; gzip

(define-public pi
  (package
    (name "pi")
    (version "0.84.1")
    ;; Relative to this file — ships with the channel's packages/ directory.
    (source (local-file "pi-bundle-0.84.1.tar.gz" "pi-bundle.tar.gz"))
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          ;; The trivial build system sets no PATH; give tar what it needs
          ;; to decompress (it invokes gzip by name).
          (setenv "PATH" (string-append #$(file-append gzip "/bin") ":"
                                        #$(file-append tar "/bin")))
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
    (inputs (list node tar gzip))
    (home-page "https://earendil.dev/pi")
    (synopsis "Coding agent CLI")
    (description
     "pi is a coding agent CLI with read, bash, edit and write tools and
session management. This package ships a pre-bundled node_modules tree; the
Node.js runtime comes from Guix.")
    (license expat)))
