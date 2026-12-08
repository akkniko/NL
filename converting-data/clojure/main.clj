;;  Индивидуальная работа: 20 программ на 20 языках программирования.
;;  Раздел 5.3 — Clojure. Преобразование EDN в JSON.
;;
;;  Программа читает input.edn, разбирает его стандартным EDN-парсером и
;;  формирует JSON вручную (без сторонних JSON-библиотек): строки, числа,
;;  логические значения, nil, keywords, векторы, списки и карты.
;;  Результат записывается в output.json (UTF-8).
;;
;;  Запуск:
;;    java -cp "clojure.jar;spec.alpha.jar;core.specs.alpha.jar;." clojure.main main.clj

(ns main
  (:require [clojure.edn :as edn]
            [clojure.string :as str]))

(defn escape-json [value]
  (let [builder (StringBuilder.)]
    (doseq [character value]
      (case character
        \" (.append builder "\\\"")
        \\ (.append builder "\\\\")
        \newline (.append builder "\\n")
        \return (.append builder "\\r")
        \tab (.append builder "\\t")
        (if (< (int character) 32)
          (.append builder (format "\\u%04x" (int character)))
          (.append builder character))))
    (.toString builder)))

(declare to-json)

(defn key->string [key]
  (cond
    (string? key) key
    (keyword? key) (name key)
    :else (throw (ex-info "JSON object keys must be strings or keywords"
                          {:key key}))))

(defn object-json [value]
  (str "{"
       (str/join ","
                 (map (fn [[k v]]
                        (str (to-json (key->string k)) ":" (to-json v)))
                      value))
       "}"))

(defn array-json [value]
  (str "[" (str/join "," (map to-json value)) "]"))

(defn to-json [value]
  (cond
    (nil? value) "null"
    (string? value) (str "\"" (escape-json value) "\"")
    (keyword? value) (str "\"" (escape-json (name value)) "\"")
    (boolean? value) (if value "true" "false")
    (number? value)
    (cond
      (ratio? value)
      (throw (ex-info "ratios are not supported in JSON" {:value value}))

      (and (float? value)
           (or (Double/isNaN (double value))
               (Double/isInfinite (double value))))
      (throw (ex-info "NaN and Infinity are not valid JSON" {:value value}))

      :else (str value))
    (map? value) (object-json value)
    (or (vector? value) (list? value) (seq? value)) (array-json value)
    :else (throw (ex-info (str "unsupported EDN value: " (pr-str value)) {}))))

(defn -main []
  (try
    (let [data (edn/read-string (slurp "input.edn"))
          json (to-json data)]
      (spit "output.json" json :encoding "UTF-8")
      (println "Wrote JSON to output.json")
      (println json))
    (catch Exception error
      (binding [*out* *err*]
        (println "ERROR:" (.getMessage error)))
      (System/exit 1))))

(-main)
