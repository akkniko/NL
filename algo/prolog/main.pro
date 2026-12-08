%  Индивидуальная работа: 20 программ на 20 языках программирования.
%  Раздел 2.3 — Prolog. Рекурсивная проверка списка на палиндром.
%
%  Предикат palindrome/1 проверяет, читается ли список одинаково слева
%  направо и справа налево. Готовая функция разворота списка не используется:
%  список рекурсивно разбирается на первый элемент, последний элемент и
%  середину, после чего сравниваются крайние элементы.
%
%  Пустой список и список из одного элемента — палиндромы.
%
%  Запуск (SWI-Prolog):
%    swipl -q -s main.pro -g main -t halt < input.txt
%
%  Формат ввода — прологовский список с точкой: [1,2,3,2,1].
%  Вывод: true или false (ошибка — в stderr, код возврата 1).

%  Палиндром: пустой список.
palindrome([]).

%  Палиндром: список из одного элемента.
palindrome([_]).

%  Палиндром: первый элемент равен последнему, а середина — палиндром.
palindrome([First | Rest]) :-
    split_last(Rest, Last, Middle),
    First =:= Last,
    palindrome(Middle).

%  split_last(+List, -Last, -ButLast)
%  Разбивает непустой список на последний элемент и список без него.
split_last([Last], Last, []).
split_last([Head | Tail], Last, [Head | Middle]) :-
    split_last(Tail, Last, Middle).

%  Точка входа.
main :-
    (   read(Term) ->
        (   Term == end_of_file ->
            write_error('empty input'),
            halt(1)
        ;   check_and_report(Term)
        )
    ;   write_error('empty input'),
        halt(1)
    ).

check_and_report(Term) :-
    (   is_list(Term) ->
        (   maplist(integer, Term) ->
            (   palindrome(Term) ->
                writeln(true)
            ;   writeln(false)
            ),
            halt(0)
        ;   write_error('list must contain integers only'),
            halt(1)
        )
    ;   write_error('expected a list of integers'),
        halt(1)
    ).

write_error(Message) :-
    format(user_error, 'ERROR: ~w~n', [Message]).
