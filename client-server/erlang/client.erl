%%  Индивидуальная работа: 20 программ на 20 языках программирования.
%%  Раздел 4.1 — Erlang. TCP-клиент для PING/PONG.
%%
%%  Клиент подключается к 127.0.0.1:9090, отправляет команду (по умолчанию
%%  PING) и печатает ответ сервера.
%%
%%  Запуск:
%%    erlc client.erl
%%    erl -noshell -run client main PING -s init stop
%%    erl -noshell -run client main HELLO -s init stop

-module(client).
-export([main/0, main/1, send/1]).

-define(DEFAULT_PORT, 9090).

main() ->
    send("PING").

main([Command]) ->
    send(Command);
main(_) ->
    io:format("Usage: client [command]~n").

send(Command) ->
    case gen_tcp:connect(
        {127, 0, 0, 1},
        ?DEFAULT_PORT,
        [binary, {packet, line}, {active, false}],
        5000
    ) of
        {ok, Socket} ->
            ok = gen_tcp:send(Socket, Command ++ "\n"),
            case gen_tcp:recv(Socket, 0, 5000) of
                {ok, Response} ->
                    io:format("~s", [Response]);
                {error, Reason} ->
                    io:format("No response: ~p~n", [Reason])
            end,
            gen_tcp:close(Socket);
        {error, Reason} ->
            io:format("Connection error: ~p~n", [Reason])
    end.
