;;; Newer Hyprland (0.56.1) for the Guix system, because the Guix channel's
;;; hyprland 0.55.4 has compositor bugs on this Intel Iris Xe GPU (broken
;;; xdg-decoration → CSD titlebars; damage tracking → missing redraws).
;;; 0.56.1 is the version that runs correctly on the same hardware on NixOS.

(define-module (hyprland-new)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix git-download)
  #:use-module (guix utils)
  #:use-module (gnu packages cpp)    ; hyprutils
  #:use-module (gnu packages wm))    ; hyprland (0.55.4, to inherit from)

;; hyprutils 0.14.0 — Hyprland 0.56.1 needs >= 0.14.0, Guix channel has 0.13.1.
(define-public hyprutils-014
  (package
    (inherit hyprutils)
    (version "0.14.0")
    (source (origin
              (method git-fetch)
              (uri (git-reference
                    (url "https://github.com/hyprwm/hyprutils")
                    (commit (string-append "v" version))))
              (file-name (git-file-name "hyprutils" version))
              (sha256
               (base32
                "01dcs9qnpymmg17pqz1w44ps6h7614n736acpzfwazzqw5biaw2y"))))))

;; Hyprland 0.56.1 — same build recipe as the Guix package, newer source,
;; and hyprutils replaced with the 0.14.0 build above.
(define-public hyprland-056
  (package
    (inherit hyprland)
    (version "0.56.1")
    (source (origin
              (method url-fetch)
              (uri (string-append "https://github.com/hyprwm/Hyprland"
                                  "/releases/download/v" version
                                  "/source-v" version ".tar.gz"))
              (modules '((guix build utils)))
              (snippet
               '(begin
                  ;; Remove bundled sources and hyprpm utility.
                  (substitute* "CMakeLists.txt"
                    (("^add_subdirectory\\(hyprpm\\).*") ""))
                  (for-each delete-file-recursively
                            '("hyprpm"
                              "subprojects"))))
              (sha256
               (base32
                "0j85l7rvjsddzm1d99fnaqza6160zm1xx89r3385h0rnfyrnxcn5"))))
    (inputs (modify-inputs (package-inputs hyprland)
              (replace "hyprutils" hyprutils-014)))))
