;;;;

(defpackage :tassels/constructable-class
  (:export #:constructable-class #:constructor-name #:constructor-lambda-list)
  (:use :c2cl :alexandria :serapeum))

(in-package :tassels/constructable-class)



(defclass constructable-class (standard-class)
  ((name        :reader constructor-name)
   (lambda-list :reader constructor-lambda-list :initarg :lambda-list)))

(defmethod validate-superclass ((c1 constructable-class) (c2 standard-class)) t)

(defun destructured-lambda-list-variables
    (&optional required optional rest keyword allow-other-keys? aux has-key?)
  (declare (ignore allow-other-keys? has-key?))
  (append required (loop for (var def) in optional collect var) (unsplice rest)
          (loop for ((key var) def suppliedp) in keyword collect var when suppliedp collect it)
          (loop for (var def) in aux collect var)))

(defun lambda-list-variables (lambda-list)
  (multiple-value-call #'destructured-lambda-list-variables
    (parse-ordinary-lambda-list lambda-list)))

(define-condition undefined-slots (warning)
  ((class :initarg :class)
   (slots :initarg :slots))
  (:report (lambda (self stream)
             (with-slots (class slots) self
               (format stream "Undefined slots for class ~a: ~{~a~^, ~}" class slots)))))

(defmethod constructor-form ((class constructable-class) &key)
  (local
    (defun gensym-supplied-p (binding)
      (destructuring-bind (name default suppliedp) binding
        (let ((actual-name (if (listp name) (cadr name) name)))
          (list name default (or suppliedp (string-gensym actual-name))))))
    
    (with-slots (lambda-list) class
      (multiple-value-bind (required optional rest keyword aok? aux key?)
          (parse-ordinary-lambda-list lambda-list)

        (let* ((class-slots (mapcar #'slot-definition-name (class-slots class)))
               (variables (destructured-lambda-list-variables required optional rest keyword aok? aux key?))
               (undefined (set-difference variables class-slots)))
          (unless (null undefined)
            (warn 'undefined-slots :class class :slots undefined)))
        
        (with-gensyms (instance)
          (let* ((optional (mapcar #'gensym-supplied-p optional))
                 (keyword (mapcar #'gensym-supplied-p keyword))
                 (lambda-list
                   (unparse-ordinary-lambda-list required optional rest keyword aok? aux key?))
                 (body
                   `(lret ((,instance (allocate-instance ,class)))
                      ,@(loop for variable in required
                              collect `(setf (slot-value ,instance ',variable) ,variable))
                      ,@(loop for (variable-list accessor)
                                in `((,optional ,#'identity)
                                     (,keyword  ,#'cadr))
                              nconc (loop for (binding default suppliedp) in variable-list
                                          for variable = (funcall accessor binding)
                                          collect (if default
                                                      `(setf (slot-value ,instance ',variable) ,variable)
                                                      `(when ,suppliedp
                                                         (setf (slot-value ,instance ',variable) ,variable)))
                                          if (symbol-package suppliedp)
                                            collect `(setf (slot-value ,instance ',suppliedp) ,suppliedp)))
                      ,@(unsplice
                         (when rest
                           `(setf (slot-value ,instance ',rest) ,rest)))
                      ,@(loop for (variable) in aux
                              collect `(setf (slot-value ,instance ',variable) ,variable))
                      (initialize-instance ,instance))))
            `(lambda ,lambda-list
               ,body)))))))

(defmethod reinitialize-instance :before ((class constructable-class) &key)
  (with-slots (name) class
    (when (fboundp name) (fmakunbound name))))

(define-condition overwriting-function-with-constructor (style-warning)
  ((function-name :initarg function-name)
   (class :initarg class))
  (:report (lambda (self stream)
             (with-slots (function-name class) self
               (format stream "Overwriting existing function ~a when defining constructor for ~a"
                       function-name class)))))

(defmethod shared-initialize :after
    ((class constructable-class) slot-names &key (constructor (list (class-name class)))
                                              (lambda-list (default-lambda-list class)))
  (declare (ignore slot-names))
  (with-slots (name) class
    (setf name (only-elt constructor)
          (slot-value class 'lambda-list) lambda-list)
    (when (fboundp name)
      (warn 'overwriting-function-with-constructor :function-name name :class class))
    (compile name (constructor-form class))))



#+nil
(defclass my-class ()
  (a b c d e f f-p g h)
  (:metaclass constructable-class)
  (:constructor make-my-class)
  (:lambda-list a b c &optional d &rest e &key (f nil f-p) g &allow-other-keys &aux (h t)))
