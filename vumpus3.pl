:- dynamic player/3.
:- dynamic wumpus/2.

player(1, 1, right).

wumpus(1, 3).

size(4).

hole(3, 1).
hole(3, 3).
hole(4, 4).

gold(2, 3).

empty(X,Y) :-
    size(Size),
    between(1, Size, X),
    between(1, Size, Y),
    \+ gold(X,Y),
    \+ hole(X,Y).

cell(X,Y) :-
	size(Size),
	between(1, Size, X),
    between(1, Size, Y).

check_border(X, Y) :-
	size(Size),
	between(1, Size, X),
	between(1, Size, Y).

/* Восприятия */
glitter(X,Y) :- 
	gold(X, Y).

breeze(X, Y) :-
	hole(X_hole, Y_hole),
	(
		X is X_hole + 1, 	Y is Y_hole, 		check_border(X, Y);
		X is X_hole - 1, 	Y is Y_hole, 		check_border(X, Y);
		X is X_hole, 		Y is Y_hole + 1, 	check_border(X, Y);
		X is X_hole, 		Y is Y_hole - 1, 	check_border(X, Y)
	).

stench(X, Y) :-
	wumpus(X_wump, Y_wump),
	(
		X is X_wump + 1, 	Y is Y_wump, 		check_border(X, Y);
		X is X_wump - 1, 	Y is Y_wump, 		check_border(X, Y);
		X is X_wump, 		Y is Y_wump + 1, 	check_border(X, Y);
		X is X_wump, 		Y is Y_wump - 1, 	check_border(X, Y)
	).

/* Движения */
turn_left :- 
	player(X, Y, Dir), 
	(
		NewDir = up, 	Dir = right;
		NewDir = left, 	Dir = up;
		NewDir = down, 	Dir = left;
		NewDir = right, Dir = down
	),
	retract(player(X, Y, Dir)),
	assert(player(X, Y, NewDir)).

turn_right :- 
	player(X, Y, Dir), 
	(
		Dir = up, 		NewDir = right;
		Dir = left,		NewDir = up;
		Dir = down, 	NewDir = left;
		Dir = right, 	NewDir = down
	),
	retract(player(X, Y, Dir)),
	assert(player(X, Y, NewDir)).

forward :-
	player(X, Y, Dir),
	(
		Dir = up,		YN is Y + 1, 	XN is X;
		Dir = left,		YN is Y, 		XN is X - 1;
		Dir = down,		YN is Y - 1,	XN is X;
		Dir = right,	YN is Y, 		XN is X + 1
	),

	(	check_border(XN, YN)	->
			true
	;		get_sence,
			false
	),

	(	hole(XN,YN) ->	
			writeln('Fell in hole'),
			writeln('Game over!'), 
			halt
	;	wumpus(XN,YN) ->
			writeln('Killed by Wumpus'),
			writeln('Game over!'), 
			halt
	;
			true
	),

	retract(player(X, Y, Dir)),
	assert(player(XN, YN, Dir)),
	get_sence,
	map.

shoot :-
	player(X, Y, Dir),
	wumpus(X_wump, Y_wump),
	(
		Dir = up,		X = X_wump,		Y_wump > Y;
		Dir = down,		X = X_wump,		Y_wump < Y;
		Dir = left,		Y = Y_wump,		X_wump < X;
		Dir = right,	Y = Y_wump,		X_wump > X	
	),
	get_sence,
	write(', scream\n'),
	retract(wumpus(X_wump, Y_wump)).

grab :-
	player(X, Y, _),
	gold(X,Y),
	writeln('You win!'),
	halt.

/* Вспомогательное */
bump(X,Y, Dir) :-
	%player(X, Y, Dir),
	cell(X,Y),
	size(Size),
	(
		Dir = up,		Y = Size;
		Dir = left,		X = 1;
		Dir = down,		Y = 1;
		Dir = right,	X = Size
	).

get_sence :- 
	player(X, Y, Dir),
	(	stench(X, Y) 		-> 	Stench = stench 	; Stench = none ),
	(	breeze(X, Y) 		-> 	Breeze = breeze 	; Breeze = none ),
	(	glitter(X, Y) 		-> 	Glitter = glitter 	; Glitter = none ),
	(	bump(X,Y,Dir) 		-> 	Bump = bump 		; Bump = none ),

	write(Stench), write(', '),
	write(Breeze), write(', '),
	write(Glitter), write(', '),
	write(Bump).

/* Отрисовка карты */

:- dynamic i/1.
:- dynamic j/1.

map_up :-
	size(Size),
	i(I), 
	(	I = 0 	->
			write('┌─'),
			In is I + 1,
			retract(i(I)),
			assert(i(In)),
			map_up

	;	I < Size ->	
			write('──┬─'),
			In is I + 1,
			retract(i(I)),
			assert(i(In)),
			map_up
	;	
			write('──┐\n'),
			retract(i(I)),
			assert(i(0))
	).

map_down :-
	size(Size),
	i(I), 
	(	I = 0 	->
			write('└─'),
			In is I + 1,
			retract(i(I)),
			assert(i(In)),
			map_down

	;	I < Size ->	
			write('──┴─'),
			In is I + 1,
			retract(i(I)),
			assert(i(In)),
			map_down
	;	
			write('──┘\n'),
			retract(i(I)),
			assert(i(0))
	).

map_cell :-
	size(Size),
	i(I0), I is I0 + 1, 
	j(J0), J is J0 + 1,
	(	wumpus(I, J) 	->	Cell = ' ♂ '
	;	gold(I,J)		->	Cell = ' ♦ '
	;	player(I,J, _)	->	Cell = ' ☺ '
	;	hole(I, J)		->	Cell = '▐▓▌'
	%;	breeze(I, J)	->	Cell = ' ≈ '
	;	Cell = '   '
	),

	(	I < Size + 1 	->
			write('│'),
			write(Cell),
			In is I0 + 1,
			retract(i(I0)),
			assert(i(In)),
			map_cell
	;	
			write('│\n'),
			retract(i(I0)),
			assert(i(0))
	).

map_line :-
	size(Size),
	i(I), 
	(	I = 0 	->
			write('├─'),
			In is I + 1,
			retract(i(I)),
			assert(i(In)),
			map_line

	;	I < Size ->	
			write('──┼─'),
			In is I + 1,
			retract(i(I)),
			assert(i(In)),
			map_line
	;	
			write('──┤\n'),
			retract(i(I)),
			assert(i(0))
	).

map_middle :-
	j(J), 
	(	J > 0 	->
			map_cell,
			map_line,
			Jn is J - 1,
			retract(j(J)),
			assert(j(Jn)),
			map_middle

	;	J = 0 	->	
			map_cell,
			Jn is J - 1,
			retract(j(J)),
			assert(j(Jn)),
			map_middle
	;	
			map_down,
			retract(j(J))
	).

map :-
	write('\n'),
	size(S),
	Size is S - 1,
	assert(j(Size)),
	assert(i(0)),
	map_up,
	map_middle,
	retract(i(_)).

/*
	writeln('┌───┬───┬───┬───┐'),
	writeln('│   │   │   │▐▓▌│'),
	writeln('├───┼───┼───┼───┤'),
	writeln('│ ♂ │ ♦ │▐▓▌│   │'),
	writeln('├───┼───┼───┼───┤'),
	writeln('│   │   │   │   │'),
	writeln('├───┼───┼───┼───┤'),
	writeln('│ ☺ │   │▐▓▌│   │'),
	writeln('└───┴───┴───┴───┘').
*/
	/*     ☻  ≈  ☺  ▓  ♂   ◘ */


/* Искусственный интелект! */

tl([_|T], Buf) :- Buf = T.

member(X, [X|_]).
member(X, [_|Y]) :- member(X,Y).

fullCheck(X, Y) :-
	check_border(X,Y),
	not(hole(X, Y)),
	not(wumpus(X, Y)).

whereCanGo(Xfrom, Yfrom, Xto, Yto) :-
	(Xto is Xfrom + 1, Yto = Yfrom, fullCheck(Xto, Yto));
	(Xto is Xfrom - 1, Yto = Yfrom, fullCheck(Xto, Yto));
	(Yto is Yfrom + 1, Xto = Xfrom, fullCheck(Xto, Yto));
	(Yto is Yfrom - 1, Xto = Xfrom, fullCheck(Xto, Yto)).

findPath((XGold, YGold), Path, [(XGold, YGold)|Path]) :-
	gold(XGold, YGold),
	writeln("Path found!").

findPath((Xcur, Ycur), Visited, Path) :-
	whereCanGo(Xcur, Ycur, Xto, Yto),
	NextStep = (Xto, Yto),
	not(member(NextStep, Visited)),
	findPath(NextStep, [NextStep|Visited], Path).


findPath(X, Y) :-
	player(PX, PY, _),
	StartCell = (PX, PY),
	findPath(StartCell, [StartCell], ReversePath),
	tl(ReversePath, Pth),
	reverse(Pth, Path),
	member((X, Y), Path).
	
	
