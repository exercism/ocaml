(* grade-school - 1.0 *)
open OUnit2
open Grade_school

let assert_lists_equal exp got _ctx =
  let printer = String.concat ";" in
  assert_equal exp got ~printer

(* The OCaml API returns the updated school, so observe whether each add
   changed the roster to get the per-student results. *)
let add_results students =
  List.fold_left_map (fun school (name, grade) ->
      let before = List.length (roster school) in
      let updated = add name grade school in
      updated, List.length (roster updated) > before
    ) empty_school students
  |> snd

let school_of_students =
  List.fold_left (fun school (name, grade) -> add name grade school) empty_school

let tests = [
  "Roster is empty when no student is added" >:: (
    let school = school_of_students [] in
    assert_lists_equal [] (roster school)
  );
  "Add a student" >:: (
    fun _ -> assert_equal [true] (add_results [("Aimee", 2)])
  );
  "Student is added to the roster" >:: (
    let school = school_of_students [("Aimee", 2)] in
    assert_lists_equal ["Aimee"] (roster school)
  );
  "Adding multiple students in the same grade in the roster" >:: (
    fun _ -> assert_equal [true; true; true] (add_results [("Blair", 2); ("James", 2); ("Paul", 2)])
  );
  "Multiple students in the same grade are added to the roster" >:: (
    let school = school_of_students [("Blair", 2); ("James", 2); ("Paul", 2)] in
    assert_lists_equal ["Blair"; "James"; "Paul"] (roster school)
  );
  "Cannot add student to same grade in the roster more than once" >:: (
    fun _ -> assert_equal [true; true; false; true] (add_results [("Blair", 2); ("James", 2); ("James", 2); ("Paul", 2)])
  );
  "Student not added to same grade in the roster more than once" >:: (
    let school = school_of_students [("Blair", 2); ("James", 2); ("James", 2); ("Paul", 2)] in
    assert_lists_equal ["Blair"; "James"; "Paul"] (roster school)
  );
  "Adding students in multiple grades" >:: (
    fun _ -> assert_equal [true; true] (add_results [("Chelsea", 3); ("Logan", 7)])
  );
  "Students in multiple grades are added to the roster" >:: (
    let school = school_of_students [("Chelsea", 3); ("Logan", 7)] in
    assert_lists_equal ["Chelsea"; "Logan"] (roster school)
  );
  "Cannot add same student to multiple grades in the roster" >:: (
    fun _ -> assert_equal [true; true; false; true] (add_results [("Blair", 2); ("James", 2); ("James", 3); ("Paul", 3)])
  );
  "Student not added to multiple grades in the roster" >:: (
    let school = school_of_students [("Blair", 2); ("James", 2); ("James", 3); ("Paul", 3)] in
    assert_lists_equal ["Blair"; "James"; "Paul"] (roster school)
  );
  "Students are sorted by grades in the roster" >:: (
    let school = school_of_students [("Jim", 3); ("Peter", 2); ("Anna", 1)] in
    assert_lists_equal ["Anna"; "Peter"; "Jim"] (roster school)
  );
  "Students are sorted by name in the roster" >:: (
    let school = school_of_students [("Peter", 2); ("Zoe", 2); ("Alex", 2)] in
    assert_lists_equal ["Alex"; "Peter"; "Zoe"] (roster school)
  );
  "Students are sorted by grades and then by name in the roster" >:: (
    let school = school_of_students [("Peter", 2); ("Anna", 1); ("Barb", 1); ("Zoe", 2); ("Alex", 2); ("Jim", 3); ("Charlie", 1)] in
    assert_lists_equal ["Anna"; "Barb"; "Charlie"; "Alex"; "Peter"; "Zoe"; "Jim"] (roster school)
  );
  "Grade is empty if no students in the roster" >:: (
    let school = school_of_students [] in
    assert_lists_equal [] (grade 1 school)
  );
  "Grade is empty if no students in that grade" >:: (
    let school = school_of_students [("Peter", 2); ("Zoe", 2); ("Alex", 2); ("Jim", 3)] in
    assert_lists_equal [] (grade 1 school)
  );
  "Student not added to same grade more than once" >:: (
    let school = school_of_students [("Blair", 2); ("James", 2); ("James", 2); ("Paul", 2)] in
    assert_lists_equal ["Blair"; "James"; "Paul"] (grade 2 school)
  );
  "Student not added to multiple grades" >:: (
    let school = school_of_students [("Blair", 2); ("James", 2); ("James", 3); ("Paul", 3)] in
    assert_lists_equal ["Blair"; "James"] (grade 2 school)
  );
  "Student not added to other grade for multiple grades" >:: (
    let school = school_of_students [("Blair", 2); ("James", 2); ("James", 3); ("Paul", 3)] in
    assert_lists_equal ["Paul"] (grade 3 school)
  );
  "Students are sorted by name in a grade" >:: (
    let school = school_of_students [("Franklin", 5); ("Bradley", 5); ("Jeff", 1)] in
    assert_lists_equal ["Bradley"; "Franklin"] (grade 5 school)
  );
]

let () =
  run_test_tt_main ("grade-school tests" >::: tests)
