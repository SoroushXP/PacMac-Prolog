% ============================================
% PacMan Game in Prolog
% A text-based PacMan game implementation
% ============================================

% Ensure double-quoted strings are treated as lists of character codes
:- set_prolog_flag(double_quotes, codes).

:- dynamic(pacman_pos/2).
:- dynamic(ghost_pos/3).
:- dynamic(pellet/2).
:- dynamic(power_pellet/2).
:- dynamic(score/1).
:- dynamic(lives/1).
:- dynamic(game_over/1).
:- dynamic(power_mode/1).
:- dynamic(power_timer/1).

% ============================================
% Maze Definition (15x15)
% # = wall, . = pellet, O = power pellet
% P = pacman start, G = ghost start
% ============================================

maze_width(15).
maze_height(15).

% Maze layout - each row from top to bottom
% Open maze design - ghosts can roam freely
maze_row(0,  "###############").
maze_row(1,  "#O...........O#").
maze_row(2,  "#.###.###.###.#").
maze_row(3,  "#.#.........#.#").
maze_row(4,  "#.#.#######.#.#").
maze_row(5,  "#.....G.G.....#").
maze_row(6,  "#.#.#.....#.#.#").
maze_row(7,  "#.#...P...#.#.#").
maze_row(8,  "#.#.#.....#.#.#").
maze_row(9,  "#.............#").
maze_row(10, "#.###.###.###.#").
maze_row(11, "#O...........O#").
maze_row(12, "#.###.###.###.#").
maze_row(13, "#.............#").
maze_row(14, "###############").

% Check if position is a wall
is_wall(X, Y) :-
    maze_row(Y, Row),
    nth0(X, Row, Char),
    Char = 0'#.

% Convert string to list helper
nth0(0, [H|_], H) :- !.
nth0(N, [_|T], C) :-
    N > 0,
    N1 is N - 1,
    nth0(N1, T, C).

% ============================================
% Game Initialization
% ============================================

init_game :-
    retractall(pacman_pos(_, _)),
    retractall(ghost_pos(_, _, _)),
    retractall(pellet(_, _)),
    retractall(power_pellet(_, _)),
    retractall(score(_)),
    retractall(lives(_)),
    retractall(game_over(_)),
    retractall(power_mode(_)),
    retractall(power_timer(_)),
    pacman_start_pos(PX, PY),
    assert(pacman_pos(PX, PY)),
    ghost_start_pos(1, G1X, G1Y),
    ghost_start_pos(2, G2X, G2Y),
    assert(ghost_pos(1, G1X, G1Y)),
    assert(ghost_pos(2, G2X, G2Y)),
    assert(score(0)),
    assert(lives(3)),
    assert(game_over(false)),
    assert(power_mode(false)),
    assert(power_timer(0)),
    init_pellets.

% Initialize pellets from maze
init_pellets :-
    forall(
        (maze_row(Y, Row), find_pellets(Row, 0, Y)),
        true
    ).

find_pellets([], _, _).
find_pellets([H|T], X, Y) :-
    (H = 0'. -> assert(pellet(X, Y)) ; true),
    (H = 0'O -> assert(power_pellet(X, Y)) ; true),
    X1 is X + 1,
    find_pellets(T, X1, Y).

% ============================================
% Display Functions
% ============================================

clear_screen :-
    nl, nl, nl, nl, nl, nl, nl, nl, nl, nl,
    nl, nl, nl, nl, nl, nl, nl, nl, nl, nl.

display_game :-
    clear_screen,
    write('====================================='), nl,
    write('         PROLOG PAC-MAN              '), nl,
    write('====================================='), nl,
    score(S), lives(L),
    format('  Score: ~w    Lives: ~w~n', [S, L]),
    power_mode(PM),
    (PM = true -> write('  *** POWER MODE ACTIVE ***') ; true), nl,
    write('-------------------------------------'), nl,
    display_maze,
    write('-------------------------------------'), nl,
    write(' Controls: w=up, s=down, a=left, d=right, q=quit'), nl,
    write('====================================='), nl.

display_maze :-
    maze_height(H),
    MaxY is H - 1,
    forall(between(0, MaxY, Y), display_row(Y)).

display_row(Y) :-
    maze_width(W),
    MaxX is W - 1,
    forall(between(0, MaxX, X), display_cell(X, Y)),
    nl.

display_cell(X, Y) :-
    (pacman_pos(X, Y) ->
        (power_mode(true) -> write('C') ; write('P'))
    ; ghost_at(X, Y) ->
        (power_mode(true) -> write('~') ; write('G'))
    ; pellet(X, Y) ->
        write('.')
    ; power_pellet(X, Y) ->
        write('O')
    ; is_wall(X, Y) ->
        write('#')
    ;
        write(' ')
    ).

ghost_at(X, Y) :-
    ghost_pos(_, X, Y).

% ============================================
% PacMan Movement
% ============================================

move_pacman(Direction) :-
    pacman_pos(X, Y),
    get_new_position(X, Y, Direction, NX, NY),
    (valid_move(NX, NY) ->
        retract(pacman_pos(X, Y)),
        assert(pacman_pos(NX, NY)),
        check_pellet(NX, NY),
        check_power_pellet(NX, NY)
    ;
        true
    ).

get_new_position(X, Y, up, X, NY) :- !, NY is Y - 1.
get_new_position(X, Y, down, X, NY) :- !, NY is Y + 1.
get_new_position(X, Y, left, NX, Y) :- !, NX is X - 1.
get_new_position(X, Y, right, NX, Y) :- !, NX is X + 1.
get_new_position(X, Y, none, X, Y) :- !.
get_new_position(X, Y, _, X, Y).  % Default: no movement for unknown directions

valid_move(X, Y) :-
    maze_width(W), maze_height(H),
    X >= 0, X < W,
    Y >= 0, Y < H,
    \+ is_wall(X, Y).

% Pellet collection
check_pellet(X, Y) :-
    (pellet(X, Y) ->
        retract(pellet(X, Y)),
        score(S),
        retract(score(S)),
        NS is S + 10,
        assert(score(NS))
    ;
        true
    ).

check_power_pellet(X, Y) :-
    (power_pellet(X, Y) ->
        retract(power_pellet(X, Y)),
        score(S),
        retract(score(S)),
        NS is S + 50,
        assert(score(NS)),
        activate_power_mode
    ;
        true
    ).

activate_power_mode :-
    retractall(power_mode(_)),
    retractall(power_timer(_)),
    assert(power_mode(true)),
    assert(power_timer(10)).

update_power_mode :-
    power_mode(true),
    power_timer(T),
    (T > 0 ->
        retract(power_timer(T)),
        NT is T - 1,
        assert(power_timer(NT))
    ;
        retractall(power_mode(_)),
        assert(power_mode(false))
    ).
update_power_mode :-
    power_mode(false).

% ============================================
% Ghost AI Movement
% ============================================

move_ghosts :-
    findall(ghost_pos(ID, X, Y), ghost_pos(ID, X, Y), Ghosts),
    move_ghosts_list(Ghosts).

% Process each ghost individually, always succeeding
move_ghosts_list([]).
move_ghosts_list([Ghost|Rest]) :-
    (move_single_ghost(Ghost) -> true ; true),  % Always succeed
    move_ghosts_list(Rest).

move_single_ghost(ghost_pos(ID, X, Y)) :-
    pacman_pos(PX, PY),
    power_mode(PM),
    (PM = true ->
        find_flee_move(X, Y, PX, PY, NX, NY)
    ;
        find_chase_move(X, Y, PX, PY, NX, NY)
    ),
    % Only update if we got valid new positions
    (nonvar(NX), nonvar(NY) ->
        (retract(ghost_pos(ID, X, Y)) ->
            assert(ghost_pos(ID, NX, NY))
        ;
            true  % Ghost already moved, skip
        )
    ;
        true  % No valid move, stay in place
    ).

% Chase PacMan - simple greedy approach
find_chase_move(X, Y, PX, PY, NX, NY) :-
    findall(move(D, MX, MY),
        (member(D, [up, down, left, right]),
         get_new_position(X, Y, D, MX, MY),
         valid_move(MX, MY)),
        Moves),
    (Moves = [] ->
        NX = X, NY = Y
    ;
        best_chase_move(Moves, PX, PY, NX, NY)
    ).

best_chase_move([move(_, MX, MY)|Rest], PX, PY, NX, NY) :-
    distance(MX, MY, PX, PY, D),
    best_chase_move_helper(Rest, PX, PY, MX, MY, D, NX, NY).

best_chase_move_helper([], _, _, BX, BY, _, BX, BY).
best_chase_move_helper([move(_, MX, MY)|Rest], PX, PY, BX, BY, BD, NX, NY) :-
    distance(MX, MY, PX, PY, D),
    (D < BD ->
        best_chase_move_helper(Rest, PX, PY, MX, MY, D, NX, NY)
    ;
        best_chase_move_helper(Rest, PX, PY, BX, BY, BD, NX, NY)
    ).

% Flee from PacMan during power mode
find_flee_move(X, Y, PX, PY, NX, NY) :-
    findall(move(D, MX, MY),
        (member(D, [up, down, left, right]),
         get_new_position(X, Y, D, MX, MY),
         valid_move(MX, MY)),
        Moves),
    (Moves = [] ->
        NX = X, NY = Y
    ;
        best_flee_move(Moves, PX, PY, NX, NY)
    ).

best_flee_move([move(_, MX, MY)|Rest], PX, PY, NX, NY) :-
    distance(MX, MY, PX, PY, D),
    best_flee_move_helper(Rest, PX, PY, MX, MY, D, NX, NY).

best_flee_move_helper([], _, _, BX, BY, _, BX, BY).
best_flee_move_helper([move(_, MX, MY)|Rest], PX, PY, BX, BY, BD, NX, NY) :-
    distance(MX, MY, PX, PY, D),
    (D > BD ->
        best_flee_move_helper(Rest, PX, PY, MX, MY, D, NX, NY)
    ;
        best_flee_move_helper(Rest, PX, PY, BX, BY, BD, NX, NY)
    ).

distance(X1, Y1, X2, Y2, D) :-
    D is abs(X1 - X2) + abs(Y1 - Y2).

% ============================================
% Collision Detection & Game State
% ============================================

check_ghost_collision :-
    pacman_pos(PX, PY),
    (ghost_pos(ID, PX, PY) ->
        power_mode(PM),
        (PM = true ->
            % Eat the ghost
            retract(ghost_pos(ID, PX, PY)),
            score(S),
            retract(score(S)),
            NS is S + 200,
            assert(score(NS)),
            % Respawn ghost at start position
            ghost_start_pos(ID, GX, GY),
            assert(ghost_pos(ID, GX, GY))
        ;
            % PacMan dies
            lose_life
        )
    ;
        true
    ).

% Ghost starting positions (used for respawn)
ghost_start_pos(1, 6, 5).
ghost_start_pos(2, 8, 5).
ghost_start_pos(_, 7, 5).  % Default fallback

% PacMan starting position
pacman_start_pos(6, 7).

lose_life :-
    lives(L),
    retract(lives(L)),
    NL is L - 1,
    assert(lives(NL)),
    (NL =< 0 ->
        retractall(game_over(_)),
        assert(game_over(true))
    ;
        % Reset PacMan to start position
        retractall(pacman_pos(_, _)),
        pacman_start_pos(PX, PY),
        assert(pacman_pos(PX, PY)),
        % Also reset ghosts to their start positions
        reset_ghosts
    ).

reset_ghosts :-
    retractall(ghost_pos(_, _, _)),
    ghost_start_pos(1, G1X, G1Y),
    ghost_start_pos(2, G2X, G2Y),
    assert(ghost_pos(1, G1X, G1Y)),
    assert(ghost_pos(2, G2X, G2Y)).

check_win :-
    (\+ pellet(_, _), \+ power_pellet(_, _) ->
        retractall(game_over(_)),
        assert(game_over(win))
    ;
        true
    ).

% ============================================
% Main Game Loop
% ============================================

play :-
    write('==========================================='), nl,
    write('        WELCOME TO PROLOG PAC-MAN!        '), nl,
    write('==========================================='), nl,
    write(''), nl,
    write('  Eat all the dots (.) to win!           '), nl,
    write('  Avoid the ghosts (G) or lose a life.   '), nl,
    write('  Power pellets (O) let you eat ghosts!  '), nl,
    write(''), nl,
    write('  Controls:                               '), nl,
    write('    w = move up                           '), nl,
    write('    s = move down                         '), nl,
    write('    a = move left                         '), nl,
    write('    d = move right                        '), nl,
    write('    q = quit game                         '), nl,
    write(''), nl,
    write('==========================================='), nl,
    write('Press Enter to start...'), nl,
    read_line_to_codes(user_input, _),
    init_game,
    game_loop.

game_loop :-
    game_over(Status),
    (Status = true ->
        display_game,
        nl, write('*** GAME OVER ***'), nl,
        score(S),
        format('Final Score: ~w~n', [S]),
        write('Thanks for playing!'), nl
    ; Status = win ->
        display_game,
        nl, write('*** CONGRATULATIONS! YOU WIN! ***'), nl,
        score(S),
        format('Final Score: ~w~n', [S]),
        write('Thanks for playing!'), nl
    ;
        display_game,
        get_input(Input),
        (Input = quit ->
            write('Thanks for playing!'), nl
        ;
            process_turn(Input),
            game_loop
        )
    ).

process_turn(Direction) :-
    move_pacman(Direction),
    check_ghost_collision,
    move_ghosts,
    check_ghost_collision,
    update_power_mode,
    check_win.

get_input(Direction) :-
    write('Your move: '),
    read_line_to_codes(user_input, Codes),
    (Codes = [] ->
        Direction = none
    ;
        Codes = [Code|_],
        char_to_direction(Code, Direction)
    ).

char_to_direction(0'w, up) :- !.
char_to_direction(0'W, up) :- !.
char_to_direction(0's, down) :- !.
char_to_direction(0'S, down) :- !.
char_to_direction(0'a, left) :- !.
char_to_direction(0'A, left) :- !.
char_to_direction(0'd, right) :- !.
char_to_direction(0'D, right) :- !.
char_to_direction(0'q, quit) :- !.
char_to_direction(0'Q, quit) :- !.
char_to_direction(_, none).

% ============================================
% Entry Point
% ============================================

:- write('PacMan loaded! Type "play." to start the game.'), nl.

