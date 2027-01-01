(* {{name}} - {{version}} *)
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
  {{#cases}}
    "{{description}}" >:: (
      {{#is_add}}
      fun _ -> assert_equal {{input.expected}} (add_results {{students}})
      {{/is_add}}
      {{^is_add}}
      let school = school_of_students {{students}} in
      assert_lists_equal {{input.expected}} ({{property}}{{#input.desiredGrade}} {{.}}{{/input.desiredGrade}} school)
      {{/is_add}}
    );
  {{/cases}}
]

let () =
  run_test_tt_main ("grade-school tests" >::: tests)
