;;;;

(defsystem "tassels"
  :description "A set of utilities for the Common Lisp Object System's Metaobject Protocol."
  :author "Estevan Castilho"
  :mailto "~tevo/public-inbox@lists.sr.ht"
  :homepage "https://sr.ht/~tevo/tassels"
  :bug-tracker "https://todo.sr.ht/~tevo/tassels"
  :source-control (:git "https://git.sr.ht/~tevo/tassels")
  :license "MIT"
  :depends-on ("tassels/all")
  :class :package-inferred-system)

(register-system-packages "closer-mop" '(:c2cl))
