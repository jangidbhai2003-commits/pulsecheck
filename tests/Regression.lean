import Pulse
open Pulse

def a : Rule := ⟨850, 1001, .alarm⟩
def w : Rule := ⟨700, 1001, .warn⟩
def p : Policy := ⟨[a, w], .normal⟩
def twice : Policy := ⟨[a, a, w], .normal⟩

example : p.readAt 699 = .normal := by decide
example : p.readAt 700 = .warn := by decide
example : p.readAt 850 = .alarm := by decide
example : p.readAt 1001 = .normal := by decide
example : firstDiff p ⟨[w, a], .normal⟩ = some 850 := by decide
example : firstDiff p twice = none := by decide
example : redundant twice = [0, 1] := by decide
example : (prune twice).rules = [a, w] := by decide
example : firstDiff ⟨[], .alarm⟩ ⟨[], .warn⟩ = some 0 := by decide
example : firstDiff ⟨[⟨0, 9, .warn⟩], .normal⟩
                    ⟨[⟨0, 9, .warn⟩], .alarm⟩ = some 9 := by decide
example : firstDiff p ⟨[a, ⟨699, 1001, .warn⟩], .alarm⟩ = some 0 := by decide
example : firstDiff ⟨[], .normal⟩ ⟨[⟨10^20, 10^20+1, .warn⟩], .normal⟩ =
    some (10^20) := by decide
