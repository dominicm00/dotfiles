(use-modules (base system)
             (base home))

(packages->manifest (append %system-packages %home-packages))
