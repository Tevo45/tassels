;;;;

(uiop:define-package :tassels/all
  (:nicknames :tassels)
  (:use :cl)
  (:use-reexport :tassels/constructable-class)
  (:import-from :mgl-pax #:defsection #:update-asdf-system-readmes #:section))

(in-package :tassels/all)



(defsection @tassels-manual (:title "***Tassels***")
  "A set of utilities for the Common Lisp Object System's Metaobject Protocol."
  (@constructable-class section))

#+nil
(update-asdf-system-readmes @tassels-manual "tassels")
