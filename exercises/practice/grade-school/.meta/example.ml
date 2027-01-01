open Base

module Int_map = Map.M(Int)
type school = string list Int_map.t

let empty_school = Map.empty (module Int)

let add name grade school =
  if Map.exists school ~f:(fun names -> List.mem names name ~equal:String.equal)
  then school
  else Map.add_multi ~key:grade ~data:name school

let grade g school =
  Map.find school g |> Option.value ~default:[] |> List.sort ~compare:String.compare

let sorted school = Map.map ~f:(List.sort ~compare:String.compare) school

let roster school = sorted school |> Map.data |> List.concat
