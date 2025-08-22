(defun c:CreateDetailSheets (/ selTexts i templateLayout centerX leftText rightText mtexts viewports newLayoutName mLeft mRight vpLeft vpRight pt j)
  (setq selTexts (ssget '((0 . "TEXT,MTEXT"))))

  (if selTexts
    (progn
      ;; Define the name of the page to duplicate from
      (setq templateLayout "Detail")
      ;; Define the X axis that splits the page into a left and right
      (setq centerX 7.9375)  
            
      (setq i 0)
      (while (< i (sslength selTexts))
        ;; get first 2 selected texts and call them left and right
        (setq leftText (ssname selTexts i))
        (setq rightText (if (< (+ i 1) (sslength selTexts))
                            (ssname selTexts (+ i 1))
                            nil))

        ;; Name new layout
        (setq newLayoutName
              (strcat
               (cdr (assoc 1 (entget leftText)))
               (if rightText
                 (strcat "_" (cdr (assoc 1 (entget rightText))))
                 "")
              )
        )
        ;; Copy template layout
        (command "_.-layout" "_copy" templateLayout newLayoutName)

        ;; move to new layout
        (command "_.layout" "_set" newLayoutName)

        ;; Select MText and Viewports in paper space of new layout
        ;; Select only MText on the template layer
        ;; for some reason numbers >11 w/ a white space before or after causes the selection to break and get nothing
        (setq mtexts (ssget "_X" (list '(0 . "MTEXT")'(8 . "Dimension")(cons 410 newLayoutName))));; need layer spec, or also considers sheet number
        (setq viewports (ssget "_X" (list '(0 . "VIEWPORT")(cons 410 newLayoutName))))

        ; ;to test why the fuck assignment break 
        ; (princ "\nMTEXTCOUNT:\n")
        ; (princ (sslength mtexts))
        
        ;; Assign left/right MText based on X
        (setq mLeft nil mRight nil)
        (setq firstText (ssname mtexts 0))
        (setq pt (cdr (assoc 10 (entget firstText))))
        (if (< (car pt) centerX)
          (setq mLeft firstText mRight (ssname mtexts 1))
          (setq mRight firstText mLeft (ssname mtexts 1))
        )

        ;; Update MText contents
        (if mLeft
          (entmod
            (subst
              (cons 1 (cdr (assoc 1 (entget leftText))))
              (assoc 1 (entget mLeft))
              (entget mLeft)
            )
          )
        )

        (if (and mRight rightText)
          (entmod
            (subst
              (cons 1 (cdr (assoc 1 (entget rightText))))
              (assoc 1 (entget mRight))
              (entget mRight)
            )
          )
        )

        ;; Assign left/right viewport based on X
        (setq vpLeft nil vpRight nil)
        (setq firstVP (ssname viewports 0))
        (setq pt (cdr (assoc 10 (entget firstVP))))
        (if (< (car pt) centerX)
          (setq vpLeft firstVP vpRight (ssname viewports 1))
          (setq vpRight firstVP vpLeft (ssname viewports 1))
        )
        
        ;; Convert AutoLISP point to VLA 3D point
        (setq leftPtVLA (vlax-3D-point (cdr (assoc 10 (entget leftText)))))
        (setq rightPtVLA (if rightText (vlax-3D-point (cdr (assoc 10 (entget rightText)))) nil))

        ;; Get VLA objects for the viewports
        (setq vpLeftObj (if vpLeft (vlax-ename->vla-object vpLeft) nil))
        (setq vpRightObj (if vpRight (vlax-ename->vla-object vpRight) nil))

        ;; Recenter left viewport
        (if (and vpLeftObj leftText)
          (progn
            (setq leftPtVLA (vlax-3D-point (cdr (assoc 10 (entget leftText)))))
            (vlax-put-property vpLeftObj 'Target leftPtVLA)
          )
        )

        ;; Recenter right viewport
        (if (and vpRightObj rightText)
          (progn
            (setq rightPtVLA (vlax-3D-point (cdr (assoc 10 (entget rightText)))))
            (vlax-put-property vpRightObj 'Target rightPtVLA)
          )
        )

        (command "_.regen")
        
        (setq i (+ i 2))
      )
    )
    (princ "\nNo text objects selected.")
  )
  (princ)
)
