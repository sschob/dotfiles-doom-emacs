;;; gptel-proofread.el -*- lexical-binding: t; -*-
;;;
;;;
(require 'cl-lib)

(defvar my/proofread-system-prompt
  "You are a meticulous proofreader. Correct ONLY spelling, grammar and punctuation errors. \
Keep the language of the text (do not translate). Do not rephrase, restyle, reorder or shorten anything. \
Preserve Org-mode syntax exactly: headings, TODO keywords, tags, property drawers, #+keywords, \
source/example blocks, LaTeX fragments, links, tables, timestamps and whitespace. \
Never touch code or math. Return the complete text only, with no explanations and no code fences.")

(defun my/gptel-proofread ()
  "Proofread the accessible part of the buffer with gptel and review via Ediff."
  (interactive)
  (let* ((orig (current-buffer))
         (text (buffer-substring-no-properties (point-min) (point-max)))
         (out  (get-buffer-create (format "*proofread: %s*" (buffer-name orig)))))
    (message "Proofreading %s ..." (buffer-name orig))
    (gptel-request text
      :system my/proofread-system-prompt
      :callback
      (lambda (response info)
        (if (not (stringp response))
            (message "Proofreading failed: %s" (plist-get info :status))
          (with-current-buffer out
            (erase-buffer)
            (insert response)
            (org-mode))
          (ediff-buffers orig out))))))


(defun my/proofread--chunks (level)
  "Split the accessible buffer into chunks at headings of LEVEL or higher."
  (save-excursion
    (goto-char (point-min))
    (let ((starts (list (point-min)))
          (re (format "^\\*\\{1,%d\\} " level)))
      (while (re-search-forward re nil t)
        (push (line-beginning-position) starts))
      (setq starts (delete-dups (nreverse starts)))
      (cl-loop for (a b) on starts
               collect (buffer-substring-no-properties a (or b (point-max)))))))

(defun my/gptel-proofread-by-heading (&optional level)
  "Proofread the buffer chunk by chunk (split at headings up to LEVEL, default 1).
Use e.g. C-u 2 to also split at second-level headings. Review the result with Ediff."
  (interactive "P")
  (let* ((level (if level (prefix-numeric-value level) 1))
         (orig (current-buffer))
         (chunks (my/proofread--chunks level))
         (total (length chunks))
         (results nil)
         (warnings nil)
         (out (get-buffer-create (format "*proofread: %s*" (buffer-name orig)))))
    (cl-labels
        ((finish ()
           (with-current-buffer out
             (erase-buffer)
             (insert (apply #'concat (nreverse results)))
             (org-mode))
           (when warnings
             (message "Looks truncated, original kept for chunk(s): %s"
                      (mapconcat #'number-to-string (reverse warnings) ", ")))
           (run-at-time 0 nil (lambda () (ediff-buffers orig out))))
         (next (rest n)
           (if (null rest)
               (finish)
             (let* ((chunk (car rest))
                    (trail (substring chunk (progn (string-match "\n*\\'" chunk)
                                                   (match-beginning 0)))))
               (message "Proofreading chunk %d/%d ..." n total)
               (gptel-request chunk
                 :system my/proofread-system-prompt
                 :callback
                 (lambda (response info)
                   (if (not (stringp response))
                       (message "Proofreading aborted at chunk %d: %s"
                                n (plist-get info :status))
                     (let ((fixed (concat (string-trim-right response) trail)))
                       ;; Sanity check: a much shorter answer means truncation
                       (if (< (length fixed) (* 0.7 (length chunk)))
                           (progn (push n warnings) (push chunk results))
                         (push fixed results)))
                     (next (cdr rest) (1+ n)))))))))
      (next chunks 1))))

(map! :after org
      :localleader
      :map org-mode-map
      "P" #'my/gptel-proofread-by-heading)

(provide 'gptel-proofread)
;;; gptel-proofread.el ends here
