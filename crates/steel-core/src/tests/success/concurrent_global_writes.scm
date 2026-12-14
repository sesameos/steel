;; The spawning thread and a native thread write globals at the same time.
;; A global write stops every other thread and waits for each to reach a
;; safepoint, so a writer waiting to become the coordinator must itself be at
;; a safepoint. The main loop keeps writing until the worker has written 1000
;; times, so the two writers always overlap.

(define main-done #f)
(define worker-writes 0)
(define main-writes 0)

(define worker
  (spawn-native-thread (lambda ()
                         (let loop ()
                           (unless main-done
                             (set! worker-writes (+ worker-writes 1))
                             (loop))))))

(let loop ()
  (set! main-writes (+ main-writes 1))
  (when (< worker-writes 1000)
    (loop)))

(set! main-done #t)
(thread-join! worker)

(assert! (>= worker-writes 1000))
(assert! (> main-writes 0))
