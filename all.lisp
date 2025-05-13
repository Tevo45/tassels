;;;;

(uiop:define-package :tassels/all
  (:nicknames :tassels)
  (:use :cl)
  (:use-reexport :tassels/constructable-class :tassels/utilities)
  (:import-from :mgl-pax #:defsection #:update-asdf-system-readmes #:section))

(in-package :tassels/all)



(defsection @tassels-manual (:title "***Tassels***")
  ("tassels" asdf:system)
  (@constructable-class section)
  (@utilities section))

#+nil
(update-asdf-system-readmes @tassels-manual "tassels")
