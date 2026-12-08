%%  Индивидуальная работа: 20 программ на 20 языках программирования.
%%  Раздел 4.1 — Erlang. TCP-сервер PING/PONG.
%%
%%  Сервер принимает по TCP текстовую строку. На команду PING отвечает PONG,
%%  на любую другую — "ERROR: expected PING". Используется gen_tcp в режиме
%%  {packet, line}: одна строка — один пакет.
%%
%%  Запуск сервера:
%%    erlc server.erl
%%    erl -noshell -run server start
%%
%%  Порт по умолчанию — 9090.

-module(server).
-export([start/0, start/1]).

-define(DEFAULT_PORT, 9090).

start() ->
    start(?DEFAULT_PORT).

start(Port) ->
    {ok, Listen} = gen_tcp:listen(
        Port,
        [binary, {packet, line}, {reuseaddr, true}, {active, false}]
    ),
    io:format("Erlang server listening on 127.0.0.1:~p~n", [Port]),
    accept_loop(Listen).

accept_loop(Listen) ->
    {ok, Socket} = gen_tcp:accept(Listen),
    Pid = spawn(fun() -> handle(Socket) end),
    ok = gen_tcp:controlling_process(Socket, Pid),
    accept_loop(Listen).

handle(Socket) ->
    case gen_tcp:recv(Socket, 0) of
        {ok, Line} ->
            Command = string:trim(binary_to_list(Line)),
            Response =
                case Command of
                    "PING" -> "PONG";
                    _ -> "ERROR: expected PING"
                end,
            ok = gen_tcp:send(Socket, Response ++ "\n"),
            handle(Socket);
        {error, _Reason} ->
            gen_tcp:close(Socket)
    end.
