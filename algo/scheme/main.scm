;;  Индивидуальная работа: 20 программ на 20 языках программирования.
;;  Раздел 2.4 — Scheme. Номер перестановки в лексикографическом порядке.
;;
;;  Программа получает перестановку различных целых чисел и вычисляет её
;;  номер (с единицы) среди всех перестановок того же набора, упорядоченных
;;  лексикографически. Номер считается рекурсивно: для текущей позиции
;;  берётся число меньших оставшихся элементов, умножается на факториал
;;  количества оставшихся позиций и прибавляется к результату.
;;
;;  Запуск (Racket):
;;    racket main.scm < input.txt
;;
;;  Формат ввода — список Scheme: (2 1 3)
;;  Вывод: номер перестановки; ошибки — сообщение и код возврата 1.

#lang racket/base

(define (factorial n)
  (if (<= n 1)
      1
      (* n (factorial (- n 1)))))

;; Сколько элементов списка строго меньше x.
(define (count-smaller x lst)
  (cond
    ((null? lst) 0)
    ((< (car lst) x) (+ 1 (count-smaller x (cdr lst))))
    (else (count-smaller x (cdr lst)))))

;; Все ли элементы списка различны.
(define (distinct? lst)
  (cond
    ((null? lst) #t)
    ((member (car lst) (cdr lst)) #f)
    (else (distinct? (cdr lst)))))

;; Номер перестановки, нумерация с единицы.
(define (permutation-rank perm)
  (let loop ((rest perm) (rank 1))
    (if (null? rest)
        rank
        (let* ((first (car rest))
               (tail (cdr rest))
               (smaller (count-smaller first tail))
               (tail-length (length tail)))
          (loop tail
                (+ rank (* smaller (factorial tail-length))))))))

(define (main)
  (let ((data (read)))
    (cond
      ((eof-object? data)
       (displayln "ERROR: empty input")
       (exit 1))
      ((not (list? data))
       (displayln "ERROR: expected a list of integers")
       (exit 1))
      ((not (andmap integer? data))
       (displayln "ERROR: list must contain integers only")
       (exit 1))
      ((not (distinct? data))
       (displayln "ERROR: elements must be distinct")
       (exit 1))
      (else
       (displayln (permutation-rank data))))))

(main)
