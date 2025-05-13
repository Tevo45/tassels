;;;;

(defpackage :tassels/constructable-class
  (:export #:constructable-class #:constructor-name #:constructor-lambda-list #:constructor-function
           #:@constructable-class)
  (:use :c2cl :alexandria :serapeum)
  (:import-from :mgl-pax #:defsection #:reader)
  (:documentation "Classes with automatically-generated constructor functions."))

(in-package :tassels/constructable-class)



(defsection @constructable-class (:title "Constructable Classes")
  (:tassels/constructable-class package)
  "CONSTRUCTABLE-CLASSes support the common pattern of having a class definition accompanied by a constructor function as an alternative for the full MAKE-INSTANCE form, by allowing the constructor form to be automatically generated during class definition. It allows for specifying the constructor function name and a custom lambda-list whose variables map to slots to initialize, but offers little support for specifying more advanced transformation or validation logic (at which point you might as well just define the constructor function yourself)."

  "```cl-transcript (:check-consistency ((:unreadable nil)))
(defclass my-class ()
  (a b (c :initform :default) d d-p)
  (:metaclass constructable-class)
  (:constructor make-my-class)
  (:lambda-list a num &key c (d t d-p) &aux (b (+ num 2))))
==> #<CONSTRUCTABLE-CLASS TASSELS/CONSTRUCTABLE-CLASS::MY-CLASS>

(make-my-class :hi 40)
==> #<MY-CLASS {1006473B43}>

(let ((o (make-my-class :hi 40)))
  (mapcar (lambda (s) (slot-value o s)) '(a b c d d-p)))
=> (:HI 42 :DEFAULT T NIL)
```"
  
  (constructable-class class)
  (constructor-name (reader constructable-class))
  (constructor-lambda-list (reader constructable-class))
  (constructor-function (reader constructable-class)))

(defclass constructable-class (standard-class)
  ((name :reader constructor-name
         :documentation "The symbol under which the constructor function is FBOUND to.")
   (lambda-list :reader constructor-lambda-list
                :documentation "The unmodified lambda-list for the constructor function.")
   (function :reader constructor-function
             :documentation "The constructor function itself."))
  (:documentation "A metaclass for classes with automatically-defined constructor functions. The name of the constructor to be defined is specified as the single item of :CONSTRUCTOR, and defaults to the class name, with the lambda-list being specified by the contents of :LAMBDA-LIST. Bindings within the lambda-list whose names correspond to existing slots are used to initialize the respective slots; &OPTIONAL and &KEY bindings whose default value is either missing or the symbol NIL use the corresponding slot's :INITFORM as it's default value, if applicable. The default lambda-list is a &KEY list whose keys are the last of the specified :INITARGs for each of the slots of the class, with slots without :INITARGs being left out. It is worthwhile mentioning that the defined constructor bypasses both MAKE-INSTANCE and the :INITARG initialization mechanism, so care must be taken not to assume, for instance, that keyword arguments received by the constructor function will be available as keyword arguments to INITIALIZE-INSTANCE (although the corresponding slots should have already been initialized). During class redefinition, the old constructor name's FDEFINITION is scrubbed whenever the current name differs from the old."))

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

(defmethod constructor-form ((class constructable-class) &key)
  (with-slots (lambda-list) class
    (multiple-value-bind (required optional rest keyword aok? aux key?)
        (parse-ordinary-lambda-list lambda-list)
      (with-gensyms (instance)
        (let* ((class-slots (mapcar #'slot-definition-name (class-slots class)))
               (variables (destructured-lambda-list-variables required optional rest keyword aok? aux key?))
               (freestanding (set-difference variables class-slots))

               (gensyms nil)
               (gensym-supplied-p
                 (lambda (binding)
                   (destructuring-bind (name default suppliedp) binding
                     (let ((actual-name (if (listp name) (cadr name) name)))
                       (list name default (or suppliedp (car (push (string-gensym actual-name) gensyms))))))))

               (optional (mapcar gensym-supplied-p optional))
               (keyword (mapcar gensym-supplied-p keyword))
               (lambda-list
                 (unparse-ordinary-lambda-list required optional rest keyword aok? aux key?))
               (body
                 `(lret ((,instance (allocate-instance ,class)))
                    ,@(loop for variable in required
                            unless (member variable freestanding)
                              collect `(setf (slot-value ,instance ',variable) ,variable))
                    ,@(loop for (variable-list accessor)
                              in `((,optional ,#'identity)
                                   (,keyword  ,#'cadr))
                            nconc (loop for (binding default suppliedp) in variable-list
                                        for variable = (funcall accessor binding)
                                        unless (member variable freestanding)
                                          collect (if default
                                                      `(setf (slot-value ,instance ',variable) ,variable)
                                                      `(when ,suppliedp
                                                         (setf (slot-value ,instance ',variable) ,variable)))
                                        unless (or (member suppliedp gensyms) (member suppliedp freestanding))
                                          collect `(setf (slot-value ,instance ',suppliedp) ,suppliedp)))
                    ,@(unsplice
                       (when (and rest (not (member rest freestanding)))
                         `(setf (slot-value ,instance ',rest) ,rest)))
                    ,@(loop for (variable) in aux
                            unless (member variable freestanding)
                              collect `(setf (slot-value ,instance ',variable) ,variable))
                    (initialize-instance ,instance))))
          `(lambda ,lambda-list
             (declare (ignorable ,@gensyms))
             ,body))))))

(defmethod default-lambda-list ((class constructable-class))
  (ensure-finalized class)
  `(&key
    ,@(loop for slot in (class-slots class)
            for initarg = (car (slot-definition-initargs slot))
            and name = (slot-definition-name slot)
            when initarg
              collect `((,initarg ,name)))))

(defmethod ensure-constructor ((class constructable-class) constructor lambda-list)
  (with-slots (name function) class
    (setf name (only-elt constructor)
          (slot-value class 'lambda-list) lambda-list)
    (compile name (constructor-form class))
    (setf function (fdefinition name))))

(defmethod shared-initialize :after ((class constructable-class) slot-names
                                     &key (constructor (list (class-name class)))
                                       (lambda-list (default-lambda-list class)))
  (declare (ignore slot-names))
  (ensure-finalized class)
  (ensure-constructor class constructor lambda-list))

(defmethod reinitialize-instance :before ((class constructable-class) &key)
  (with-slots (name) class
    (when (fboundp name) (fmakunbound name))))



#+nil
(defclass my-class ()
  (a b c d e f f-p g h)
  (:metaclass constructable-class)
  (:constructor make-my-class)
  (:lambda-list a b c non-existing &rest e &key (f nil f-p) g &allow-other-keys &aux (h non-existing)))
