#  Индивидуальная работа: 20 программ на 20 языках программирования.
#  Раздел 3.3 — Ruby. Среднее арифметическое по трём оценкам.
#
#  Программа запрашивает имя и три целых числа, проверяет корректность,
#  вычисляет среднее арифметическое и сохраняет отчёт в report.txt.
#
#  Запуск:
#    ruby main.rb
#    ruby main.rb < input.txt

$stdout.set_encoding(Encoding::UTF_8)
$stderr.set_encoding(Encoding::UTF_8)

def read_value(prompt)
  print prompt
  $stdout.flush

  line = $stdin.gets
  return nil if line.nil?

  line.chomp
end

name = read_value("Student name: ")
if name.nil? || name.strip.empty?
  warn "ERROR: name is required"
  exit 1
end
name = name.strip

marks = []

3.times do |index|
  raw = read_value("Mark #{index + 1}: ")

  if raw.nil? || raw.strip.match(/\A\d+\z/).nil?
    warn "ERROR: mark must be a non-negative integer"
    exit 1
  end

  value = raw.to_i
  if value > 100
    warn "ERROR: mark must be between 0 and 100"
    exit 1
  end

  marks << value
end

average = marks.sum / 3.0

report = <<~TEXT
  Student: #{name}
  Marks: #{marks.join(', ')}
  Average: #{format('%.2f', average)}
TEXT

print report
File.write("report.txt", report, encoding: Encoding::UTF_8)
