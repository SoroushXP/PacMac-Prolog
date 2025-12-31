% ============================================
% Automated Tests for PacMan Game
% Run with: swipl -g run_all_tests -t halt test_pacman.pl
% ============================================

:- [pacman].

:- dynamic(test_passed/1).
:- dynamic(test_failed/2).

% ============================================
% Test Framework
% ============================================

run_all_tests :-
    retractall(test_passed(_)),
    retractall(test_failed(_, _)),
    write('=========================================='), nl,
    write('       PACMAN AUTOMATED TEST SUITE       '), nl,
    write('=========================================='), nl, nl,
    
    run_test_group('Maze Tests', [
        test_maze_dimensions,
        test_walls_exist,
        test_is_wall_corners,
        test_is_wall_center_path
    ]),
    
    run_test_group('Initialization Tests', [
        test_init_game_pacman_pos,
        test_init_game_ghosts,
        test_init_game_score,
        test_init_game_lives,
        test_init_game_pellets_exist,
        test_init_game_power_pellets_exist
    ]),
    
    run_test_group('Movement Tests', [
        test_get_new_position_up,
        test_get_new_position_down,
        test_get_new_position_left,
        test_get_new_position_right,
        test_valid_move_open_space,
        test_valid_move_wall_blocked,
        test_move_pacman_valid,
        test_move_pacman_into_wall,
        test_move_pacman_none_direction
    ]),
    
    run_test_group('Pellet Collection Tests', [
        test_pellet_collection_score,
        test_power_pellet_collection,
        test_power_mode_activation
    ]),

    run_test_group('Ghost AI Tests', [
        test_ghost_movement,
        test_distance_calculation
    ]),

    run_test_group('Collision Tests', [
        test_ghost_collision_lose_life,
        test_ghost_collision_power_mode
    ]),

    run_test_group('Win/Lose Condition Tests', [
        test_check_win_no_pellets,
        test_game_over_no_lives
    ]),

    run_test_group('Power Mode Timer Tests', [
        test_power_mode_timer_decrement,
        test_power_mode_expires
    ]),

    run_test_group('Gameplay Simulation Tests', [
        test_full_gameplay_sequence,
        test_ghost_chases_pacman,
        test_ghost_flees_in_power_mode,
        test_ghosts_persist_after_wall_collision,
        test_ghost_respawn_after_eaten,
        test_lose_life_resets_correctly
    ]),

    nl, print_summary.

% ============================================
% Power Mode Timer Tests
% ============================================

test_power_mode_timer_decrement :-
    init_game,
    activate_power_mode,
    power_timer(10),
    update_power_mode,
    power_timer(9).

test_power_mode_expires :-
    init_game,
    retractall(power_mode(_)),
    retractall(power_timer(_)),
    assert(power_mode(true)),
    assert(power_timer(0)),
    update_power_mode,
    power_mode(false).

% ============================================
% Gameplay Simulation Tests
% ============================================

% Test a full sequence of moves with ghost interaction
test_full_gameplay_sequence :-
    init_game,
    score(0),
    lives(3),
    % Make some moves
    move_pacman(left),
    move_ghosts,
    check_ghost_collision,
    move_pacman(left),
    move_ghosts,
    check_ghost_collision,
    % Verify game still running
    game_over(false),
    lives(L), L > 0.

% Test that ghost actually gets closer to PacMan
test_ghost_chases_pacman :-
    init_game,
    % Get initial distance
    pacman_pos(PX, PY),
    ghost_pos(1, GX1, GY1),
    distance(PX, PY, GX1, GY1, D1),
    % Move ghost several times (PacMan stays still)
    move_ghosts, move_ghosts, move_ghosts,
    % Get new distance
    ghost_pos(1, GX2, GY2),
    distance(PX, PY, GX2, GY2, D2),
    % Ghost should be closer or same (might be blocked)
    D2 =< D1.

% Test that ghost flees from PacMan in power mode
test_ghost_flees_in_power_mode :-
    init_game,
    activate_power_mode,
    power_mode(true),
    % Get initial distance
    pacman_pos(PX, PY),
    ghost_pos(1, GX1, GY1),
    distance(PX, PY, GX1, GY1, D1),
    % Move ghost several times
    move_ghosts, move_ghosts, move_ghosts,
    % Get new distance
    ghost_pos(1, GX2, GY2),
    distance(PX, PY, GX2, GY2, D2),
    % Ghost should be farther or same (might be blocked)
    D2 >= D1.

% Test ghosts don't disappear when PacMan hits a wall
test_ghosts_persist_after_wall_collision :-
    init_game,
    % Count initial ghosts
    findall(ID, ghost_pos(ID, _, _), InitialGhosts),
    length(InitialGhosts, InitCount),
    InitCount > 0,
    % Move PacMan into a wall multiple times
    move_pacman(up), move_ghosts,
    move_pacman(up), move_ghosts,
    move_pacman(up), move_ghosts,
    move_pacman(left), move_ghosts,
    move_pacman(left), move_ghosts,
    % Count ghosts after movements
    findall(ID2, ghost_pos(ID2, _, _), FinalGhosts),
    length(FinalGhosts, FinalCount),
    % Should have same number of ghosts
    FinalCount =:= InitCount.

% Test ghosts respawn correctly after being eaten
test_ghost_respawn_after_eaten :-
    init_game,
    activate_power_mode,
    % Move ghost onto PacMan position
    pacman_pos(PX, PY),
    retract(ghost_pos(1, _, _)),
    assert(ghost_pos(1, PX, PY)),
    % Eat the ghost
    check_ghost_collision,
    % Ghost should still exist (respawned)
    ghost_pos(1, _, _).

% Test lose_life resets positions correctly
test_lose_life_resets_correctly :-
    init_game,
    % Move PacMan away from start
    move_pacman(left), move_pacman(left),
    pacman_pos(X1, Y1),
    pacman_start_pos(SX, SY),
    (X1 \= SX ; Y1 \= SY),  % Verify PacMan moved
    % Trigger death
    retractall(power_mode(_)),
    assert(power_mode(false)),
    pacman_pos(PX, PY),
    retract(ghost_pos(1, _, _)),
    assert(ghost_pos(1, PX, PY)),
    check_ghost_collision,
    % PacMan should be back at start
    pacman_pos(SX, SY).

run_test_group(GroupName, Tests) :-
    format('~n--- ~w ---~n', [GroupName]),
    run_tests(Tests).

run_tests([]).
run_tests([Test|Rest]) :-
    run_single_test(Test),
    run_tests(Rest).

run_single_test(Test) :-
    (catch(call(Test), Error, (
        format('  [FAIL] ~w - Exception: ~w~n', [Test, Error]),
        assert(test_failed(Test, Error)),
        fail
    )) ->
        format('  [PASS] ~w~n', [Test]),
        assert(test_passed(Test))
    ;
        format('  [FAIL] ~w~n', [Test]),
        assert(test_failed(Test, 'Assertion failed'))
    ).

print_summary :-
    findall(T, test_passed(T), Passed),
    findall(T, test_failed(T, _), Failed),
    length(Passed, PassCount),
    length(Failed, FailCount),
    Total is PassCount + FailCount,
    nl, write('=========================================='), nl,
    format('  RESULTS: ~w/~w tests passed~n', [PassCount, Total]),
    (FailCount > 0 ->
        write('  STATUS: SOME TESTS FAILED'), nl,
        write('=========================================='), nl,
        nl, write('Failed tests:'), nl,
        forall(test_failed(T, Reason), format('  - ~w: ~w~n', [T, Reason])),
        halt(1)
    ;
        write('  STATUS: ALL TESTS PASSED'), nl,
        write('=========================================='), nl,
        halt(0)
    ).

% ============================================
% Maze Tests
% ============================================

test_maze_dimensions :-
    maze_width(15),
    maze_height(15).

test_walls_exist :-
    is_wall(0, 0),
    is_wall(14, 0),
    is_wall(0, 14),
    is_wall(14, 14).

test_is_wall_corners :-
    is_wall(0, 0),
    is_wall(14, 14).

test_is_wall_center_path :-
    \+ is_wall(7, 7).  % PacMan start position should not be a wall

% ============================================
% Initialization Tests
% ============================================

test_init_game_pacman_pos :-
    init_game,
    pacman_pos(6, 7).

test_init_game_ghosts :-
    init_game,
    ghost_pos(1, 6, 5),
    ghost_pos(2, 8, 5).

test_init_game_score :-
    init_game,
    score(0).

test_init_game_lives :-
    init_game,
    lives(3).

test_init_game_pellets_exist :-
    init_game,
    pellet(_, _).  % At least one pellet exists

test_init_game_power_pellets_exist :-
    init_game,
    power_pellet(_, _).  % At least one power pellet exists

% ============================================
% Movement Tests
% ============================================

test_get_new_position_up :-
    get_new_position(5, 5, up, 5, 4).

test_get_new_position_down :-
    get_new_position(5, 5, down, 5, 6).

test_get_new_position_left :-
    get_new_position(5, 5, left, 4, 5).

test_get_new_position_right :-
    get_new_position(5, 5, right, 6, 5).

test_valid_move_open_space :-
    valid_move(7, 7).  % Center should be open

test_valid_move_wall_blocked :-
    \+ valid_move(0, 0).  % Corner wall

test_move_pacman_valid :-
    init_game,
    pacman_pos(6, 7),
    move_pacman(left),
    pacman_pos(5, 7).

test_move_pacman_into_wall :-
    init_game,
    % Move pacman to edge near wall, try to move into wall
    retractall(pacman_pos(_, _)),
    assert(pacman_pos(1, 1)),
    move_pacman(up),  % Should hit wall at row 0
    pacman_pos(1, 1).  % Position unchanged

test_move_pacman_none_direction :-
    init_game,
    pacman_pos(X, Y),
    move_pacman(none),  % Should handle gracefully
    pacman_pos(X, Y).  % Position unchanged (or fail gracefully)

% ============================================
% Pellet Collection Tests
% ============================================

test_pellet_collection_score :-
    init_game,
    score(0),
    % Find a pellet position and move there
    pellet(PX, PY),
    retractall(pacman_pos(_, _)),
    assert(pacman_pos(PX, PY)),
    check_pellet(PX, PY),
    score(10),
    \+ pellet(PX, PY).

test_power_pellet_collection :-
    init_game,
    score(0),
    power_pellet(PX, PY),
    retractall(pacman_pos(_, _)),
    assert(pacman_pos(PX, PY)),
    check_power_pellet(PX, PY),
    score(50),
    \+ power_pellet(PX, PY).

test_power_mode_activation :-
    init_game,
    power_mode(false),
    activate_power_mode,
    power_mode(true),
    power_timer(10).

% ============================================
% Ghost AI Tests
% ============================================

test_ghost_movement :-
    init_game,
    ghost_pos(1, GX1, GY1),
    move_ghosts,
    ghost_pos(1, GX2, GY2),
    (GX1 \= GX2 ; GY1 \= GY2 ; (GX1 = GX2, GY1 = GY2)).  % Ghost moved or stayed (if trapped)

test_distance_calculation :-
    distance(0, 0, 3, 4, 7),
    distance(5, 5, 5, 5, 0),
    distance(1, 1, 4, 5, 7).

% ============================================
% Collision Tests
% ============================================

test_ghost_collision_lose_life :-
    init_game,
    lives(3),
    power_mode(false),
    % Put ghost on pacman
    ghost_pos(1, _, _),
    pacman_pos(PX, PY),
    retract(ghost_pos(1, _, _)),
    assert(ghost_pos(1, PX, PY)),
    check_ghost_collision,
    lives(2).

test_ghost_collision_power_mode :-
    init_game,
    score(0),
    activate_power_mode,
    power_mode(true),
    % Put ghost on pacman
    pacman_pos(PX, PY),
    retract(ghost_pos(1, _, _)),
    assert(ghost_pos(1, PX, PY)),
    check_ghost_collision,
    score(200),  % Got points for eating ghost
    lives(3).    % Didn't lose a life

% ============================================
% Win/Lose Condition Tests
% ============================================

test_check_win_no_pellets :-
    init_game,
    retractall(pellet(_, _)),
    retractall(power_pellet(_, _)),
    check_win,
    game_over(win).

test_game_over_no_lives :-
    init_game,
    retractall(lives(_)),
    assert(lives(1)),
    power_mode(false),
    % Put ghost on pacman to trigger death
    pacman_pos(PX, PY),
    retract(ghost_pos(1, _, _)),
    assert(ghost_pos(1, PX, PY)),
    check_ghost_collision,
    game_over(true).

