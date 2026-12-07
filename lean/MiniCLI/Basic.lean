namespace MiniCLI

def validSegment (s : String) : Bool :=
  s != "" &&
  s != "." &&
  s != ".." &&
  !s.any (fun c => c == '/' || c == '\\' || c == ':' || c == '\x00')

def parseRelPath (raw : String) : Option (List String) :=
  let segs := raw.splitOn "/"
  if segs.all validSegment then some segs else none

def rot90Step (p : Nat × Nat) : Nat × Nat :=
  (100 - p.2, p.1)

def rot90 (x y deg : Nat) : Nat × Nat :=
  match deg % 360 with
  | 0 => (x, y)
  | 90 => (100 - y, x)
  | 180 => (100 - x, 100 - y)
  | 270 => (y, 100 - x)
  | _ => (x, y)

def escapePosixChars : List Char → List Char
  | [] => []
  | '\'' :: cs => '\'' :: '\\' :: '\'' :: '\'' :: escapePosixChars cs
  | c :: cs => c :: escapePosixChars cs

def quotePosix (s : String) : String :=
  "'" ++ String.ofList (escapePosixChars s.toList) ++ "'"

def escapePwshChars : List Char → List Char
  | [] => []
  | '\'' :: cs => '\'' :: '\'' :: escapePwshChars cs
  | c :: cs => c :: escapePwshChars cs

def quotePwsh (s : String) : String :=
  "'" ++ String.ofList (escapePwshChars s.toList) ++ "'"

end MiniCLI
