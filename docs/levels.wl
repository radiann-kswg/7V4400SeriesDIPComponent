(* 7V44 2026-12-19, ideal threshold model. No assigned pinout or bit order. *)
Module[{levels, bounds, one, inv, cases, control},
 levels = 5 + (5/3) {-3, -1, 1, 3};
 bounds = {5/3, 5, 25/3};
 one[x_] := With[{a = x > bounds[[1]], b = x > bounds[[2]], c = x > bounds[[3]]},
    Boole /@ {a && b && c, a && b && !c, a && !b && !c, !a && !b && !c}];
 inv[x_] := one[x].levels;
 cases = Tuples[{levels, {-1/4, 0, 1/4}}];
 control = Select[levels, one[#].levels[[{1, 3, 2, 4}]] != 10 - # &];
 {$Version, levels, Min[Abs[Flatten[Outer[Subtract, levels, bounds]]]] - 1/4,
  Length[cases], Count[cases, {x_, e_} /; Total[one[x + e]] != 1 || inv[x + e] != 10 - x],
  control}
]
