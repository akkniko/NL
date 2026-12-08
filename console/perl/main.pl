#!/usr/bin/perl
#  Индивидуальная работа: 20 программ на 20 языках программирования.
#  Раздел 3.2 — Perl. Самые длинные строки текстового файла.
#
#  Программа читает input.txt, находит строки максимальной длины (в символах,
#  а не в байтах), выводит их в консоль и сохраняет отчёт в report.txt.
#  Для каждой строки указываются номер, длина и содержимое.
#
#  Запуск:
#    perl main.pl

use strict;
use warnings;

my $INPUT  = "input.txt";
my $OUTPUT = "report.txt";

open(my $in, '<:encoding(UTF-8)', $INPUT)
    or do {
        print STDERR "ERROR: cannot open $INPUT: $!\n";
        exit 1;
    };

my @lines;
while (my $line = <$in>) {
    chomp $line;
    $line =~ s/\r\z//;
    push @lines, $line;
}
close($in);

if (@lines == 0) {
    print "File is empty.\n";
    exit 0;
}

my $max_length = -1;
my @longest;

for my $index (0 .. $#lines) {
    my $length = length($lines[$index]);

    if ($length > $max_length) {
        $max_length = $length;
        @longest = ([$index + 1, $length, $lines[$index]]);
    }
    elsif ($length == $max_length) {
        push @longest, [$index + 1, $length, $lines[$index]];
    }
}

open(my $out, '>:encoding(UTF-8)', $OUTPUT)
    or do {
        print STDERR "ERROR: cannot write $OUTPUT: $!\n";
        exit 1;
    };

binmode(STDOUT, ':encoding(UTF-8)');

for my $record (@longest) {
    my ($number, $length, $text) = @$record;
    my $message = sprintf("Line %d (length %d): %s\n", $number, $length, $text);
    print $message;
    print $out $message;
}

close($out);
