;;;;

(defpackage :tassels/utilities
  (:export #:@utilities #:clone

           #:lambda-list-variables #:destructured-lambda-list-variables)
  (:use :c2cl :alexandria :serapeum)
  (:import-from :mgl-pax #:defsection)
  (:documentation "Miscellaneous utilities too small for their own package."))

(in-package :tassels/utilities)



(defsection @utilities (:title "Miscellaneous Utilities")
  (:tassels/utilities package)

  (clone generic-function)

  (lambda-list-variables function)
  (destructured-lambda-list-variables function))



;;; Given that we have this, wouldn't it be nice to have a metaclass whose slot storage is backed by
;;; a persistent data structure?
(defgeneric clone (object &rest initargs &key &allow-other-keys)
  (:documentation "Create a new object with the same slot values as OBJECT, then reinitialize it with INITARGS.")
  (:method ((object standard-object) &rest initargs &key &allow-other-keys &aux (class (class-of object)))
    (lret ((new-object (allocate-instance class)))
      (loop for slot in (class-slots class) for slot-name = (slot-definition-name slot) do
        (when (slot-boundp object slot-name)
          (setf (slot-value new-object slot-name) (slot-value object slot-name))))
      (apply #'reinitialize-instance new-object initargs))))



(defun destructured-lambda-list-variables
    (&optional required optional rest keyword allow-other-keys? aux has-key?)
  "Given every composing clause of a lambda-list, return all variables declared therein."
  (declare (ignore allow-other-keys? has-key?))
  (append required (loop for (var def) in optional collect var) (unsplice rest)
          (loop for ((key var) def suppliedp) in keyword collect var when suppliedp collect it)
          (loop for (var def) in aux collect var)))

(defun lambda-list-variables (lambda-list)
  "Return every variable declared within LAMBDA-LIST."
  (multiple-value-call #'destructured-lambda-list-variables
    (parse-ordinary-lambda-list lambda-list)))
