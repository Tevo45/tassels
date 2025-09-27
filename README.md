<a id="x-28TASSELS-2FALL-3A-40TASSELS-MANUAL-20MGL-PAX-3ASECTION-29"></a>

# ***Tassels***

## Table of Contents

- [1 Constructable Classes][3839]
- [2 Miscellaneous Utilities][2cb7]

###### \[in package TASSELS/ALL with nicknames TASSELS\]
<a id="x-28-22tassels-22-20ASDF-2FSYSTEM-3ASYSTEM-29"></a>

- [system] **"tassels"**
    - _Description:_ A set of utilities for the Common Lisp Object System's Metaobject Protocol.
    - _Licence:_ MIT
    - _Author:_ Estevan Castilho
    - _Mailto:_ [~tevo/public-inbox@lists.sr.ht](mailto:~tevo/public-inbox@lists.sr.ht)
    - _Homepage:_ [https://sr.ht/~tevo/tassels](https://sr.ht/~tevo/tassels)
    - _Bug tracker:_ [https://todo.sr.ht/~tevo/tassels](https://todo.sr.ht/~tevo/tassels)
    - _Source control:_ [GIT](https://git.sr.ht/~tevo/tassels)
    - *Depends on:* tassels/all

<a id="x-28TASSELS-2FCONSTRUCTABLE-CLASS-3A-40CONSTRUCTABLE-CLASS-20MGL-PAX-3ASECTION-29"></a>

## 1 Constructable Classes

###### \[in package TASSELS/CONSTRUCTABLE-CLASS\]
<a id="x-28-22TASSELS-2FCONSTRUCTABLE-CLASS-22-20PACKAGE-29"></a>

- [package] **"TASSELS/CONSTRUCTABLE-CLASS"**

    Classes with automatically-generated constructor functions.

[`CONSTRUCTABLE-CLASS`][0413]es support the common pattern of having a class definition accompanied by a constructor function as an alternative for the full [`MAKE-INSTANCE`][dddd] form, by allowing the constructor form to be automatically generated during class definition. It allows for specifying the constructor function name and a custom lambda-list whose variables map to slots to initialize, but offers little support for specifying more advanced transformation or validation logic (at which point you might as well just define the constructor function yourself).

```common-lisp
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
```


<a id="x-28TASSELS-2FCONSTRUCTABLE-CLASS-3ACONSTRUCTABLE-CLASS-20CLASS-29"></a>

- [class] **CONSTRUCTABLE-CLASS** *[STANDARD-CLASS][c77f]*

    A metaclass for classes with automatically-defined constructor functions. The name of the constructor to be defined is specified as the single item of `:CONSTRUCTOR`, and defaults to the class name, with the lambda-list being specified by the contents of `:LAMBDA-LIST`. Bindings within the lambda-list whose names correspond to existing slots are used to initialize the respective slots; [`&OPTIONAL`][4336] and [`&KEY`][4336] bindings whose default value is either missing or the symbol `NIL` use the corresponding slot's `:INITFORM` as it's default value, if applicable. The default lambda-list is a [`&KEY`][4336] list whose keys are the last of the specified `:INITARG`s for each of the slots of the class, with slots without `:INITARG`s being left out. It is worthwhile mentioning that the defined constructor bypasses both [`MAKE-INSTANCE`][dddd] and the `:INITARG` initialization mechanism, so care must be taken not to assume, for instance, that keyword arguments received by the constructor function will be available as keyword arguments to [`INITIALIZE-INSTANCE`][1466] (although the corresponding slots should have already been initialized). During class redefinition, the old constructor name's [`FDEFINITION`][eea4] is scrubbed whenever the current name differs from the old.

<a id="x-28TASSELS-2FCONSTRUCTABLE-CLASS-3ACONSTRUCTOR-NAME-20-28MGL-PAX-3AREADER-20TASSELS-2FCONSTRUCTABLE-CLASS-3ACONSTRUCTABLE-CLASS-29-29"></a>

- [reader] **CONSTRUCTOR-NAME** *[CONSTRUCTABLE-CLASS][0413]*

    The symbol under which the constructor function is FBOUND to.

<a id="x-28TASSELS-2FCONSTRUCTABLE-CLASS-3ACONSTRUCTOR-LAMBDA-LIST-20-28MGL-PAX-3AREADER-20TASSELS-2FCONSTRUCTABLE-CLASS-3ACONSTRUCTABLE-CLASS-29-29"></a>

- [reader] **CONSTRUCTOR-LAMBDA-LIST** *[CONSTRUCTABLE-CLASS][0413]*

    The unmodified lambda-list for the constructor function.

<a id="x-28TASSELS-2FCONSTRUCTABLE-CLASS-3ACONSTRUCTOR-FUNCTION-20-28MGL-PAX-3AREADER-20TASSELS-2FCONSTRUCTABLE-CLASS-3ACONSTRUCTABLE-CLASS-29-29"></a>

- [reader] **CONSTRUCTOR-FUNCTION** *[CONSTRUCTABLE-CLASS][0413]*

    The constructor function itself.

<a id="x-28TASSELS-2FUTILITIES-3A-40UTILITIES-20MGL-PAX-3ASECTION-29"></a>

## 2 Miscellaneous Utilities

###### \[in package TASSELS/UTILITIES\]
<a id="x-28-22TASSELS-2FUTILITIES-22-20PACKAGE-29"></a>

- [package] **"TASSELS/UTILITIES"**

    Miscellaneous utilities too small for their own package.

<a id="x-28TASSELS-2FUTILITIES-3ACLONE-20GENERIC-FUNCTION-29"></a>

- [generic-function] **CLONE** *OBJECT &REST INITARGS &KEY &ALLOW-OTHER-KEYS*

    Create a new object with the same slot values as `OBJECT`, then reinitialize it with `INITARGS`.

<a id="x-28TASSELS-2FUTILITIES-3ALAMBDA-LIST-VARIABLES-20FUNCTION-29"></a>

- [function] **LAMBDA-LIST-VARIABLES** *LAMBDA-LIST*

    Return every variable declared within `LAMBDA-LIST`.

<a id="x-28TASSELS-2FUTILITIES-3ADESTRUCTURED-LAMBDA-LIST-VARIABLES-20FUNCTION-29"></a>

- [function] **DESTRUCTURED-LAMBDA-LIST-VARIABLES** *&OPTIONAL REQUIRED OPTIONAL REST KEYWORD ALLOW-OTHER-KEYS? AUX HAS-KEY?*

    Given every composing clause of a lambda-list, return all variables declared therein.

  [0413]: #x-28TASSELS-2FCONSTRUCTABLE-CLASS-3ACONSTRUCTABLE-CLASS-20CLASS-29 "TASSELS/CONSTRUCTABLE-CLASS:CONSTRUCTABLE-CLASS CLASS"
  [1466]: http://www.lispworks.com/documentation/HyperSpec/Body/f_init_i.htm "INITIALIZE-INSTANCE (MGL-PAX:CLHS GENERIC-FUNCTION)"
  [2cb7]: #x-28TASSELS-2FUTILITIES-3A-40UTILITIES-20MGL-PAX-3ASECTION-29 "Miscellaneous Utilities"
  [3839]: #x-28TASSELS-2FCONSTRUCTABLE-CLASS-3A-40CONSTRUCTABLE-CLASS-20MGL-PAX-3ASECTION-29 "Constructable Classes"
  [4336]: http://www.lispworks.com/documentation/HyperSpec/Body/03_da.htm '"3.4.1" (MGL-PAX:CLHS MGL-PAX:SECTION)'
  [c77f]: http://www.lispworks.com/documentation/HyperSpec/Body/t_std_cl.htm "STANDARD-CLASS (MGL-PAX:CLHS CLASS)"
  [dddd]: http://www.lispworks.com/documentation/HyperSpec/Body/f_mk_ins.htm "MAKE-INSTANCE (MGL-PAX:CLHS GENERIC-FUNCTION)"
  [eea4]: http://www.lispworks.com/documentation/HyperSpec/Body/f_fdefin.htm "FDEFINITION (MGL-PAX:CLHS FUNCTION)"

* * *
###### \[generated by [MGL-PAX](https://github.com/melisgl/mgl-pax)\]
