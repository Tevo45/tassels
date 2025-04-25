;;;;

(defsystem "tassels"
  :depends-on ("tassels/all")
  :class :package-inferred-system)

(register-system-packages "closer-mop" '(:c2cl))
