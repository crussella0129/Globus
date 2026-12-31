import Init.Data.ByteArray.Lemmas

/-!
# Pure Lean 4 SHA-256 (FIPS 180-4)

Pure `ByteArray` compression, padding, and lowercase hex encoding. Tested at
runtime against published FIPS 180-4 vectors via `sha256FipsVectorsOk` (never
via `native_decide`, so proofs stay free of `Lean.ofReduceBool` / native axioms).
-/

namespace Globus

def sha256K : Array UInt32 := #[
  0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
  0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
  0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
  0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
  0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
  0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
  0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
  0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
]

def sha256H0 : Array UInt32 := #[
  0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
  0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19
]

def rotr32 (x : UInt32) (n : UInt32) : UInt32 :=
  (x >>> n) ||| (x <<< (32 - n))

def sha256Compress (state : Array UInt32) (block : ByteArray) (offset : Nat) : Array UInt32 := Id.run do
  let mut w : Array UInt32 := Array.replicate 64 0
  for i in [0:16] do
    let j := offset + i * 4
    let v : UInt32 :=
      ((block[j]!.toUInt32) <<< 24) |||
      ((block[j+1]!.toUInt32) <<< 16) |||
      ((block[j+2]!.toUInt32) <<< 8) |||
      (block[j+3]!.toUInt32)
    w := w.set! i v
  for i in [16:64] do
    let s0 := (rotr32 w[i-15]! 7) ^^^ (rotr32 w[i-15]! 18) ^^^ (w[i-15]! >>> 3)
    let s1 := (rotr32 w[i-2]! 17) ^^^ (rotr32 w[i-2]! 19) ^^^ (w[i-2]! >>> 10)
    w := w.set! i (w[i-16]! + s0 + w[i-7]! + s1)
  let mut a := state[0]!
  let mut b := state[1]!
  let mut c := state[2]!
  let mut d := state[3]!
  let mut e := state[4]!
  let mut f := state[5]!
  let mut g := state[6]!
  let mut h := state[7]!
  for i in [0:64] do
    let S1 := (rotr32 e 6) ^^^ (rotr32 e 11) ^^^ (rotr32 e 25)
    let ch := (e &&& f) ^^^ ((~~~e) &&& g)
    let temp1 := h + S1 + ch + sha256K[i]! + w[i]!
    let S0 := (rotr32 a 2) ^^^ (rotr32 a 13) ^^^ (rotr32 a 22)
    let maj := (a &&& b) ^^^ (a &&& c) ^^^ (b &&& c)
    let temp2 := S0 + maj
    h := g; g := f; f := e; e := d + temp1; d := c; c := b; b := a; a := temp1 + temp2
  return #[state[0]! + a, state[1]! + b, state[2]! + c, state[3]! + d,
           state[4]! + e, state[5]! + f, state[6]! + g, state[7]! + h]

def sha256Pad (msg : ByteArray) : ByteArray := Id.run do
  let lenBits : UInt64 := (UInt64.ofNat msg.size) * 8
  let mut out : ByteArray := msg.push 0x80
  while out.size % 64 != 56 do
    out := out.push 0
  for i in [0:8] do
    out := out.push ((lenBits >>> (UInt64.ofNat ((7 - i) * 8))).toUInt8 &&& 0xff)
  return out

def sha256Bytes (msg : ByteArray) : ByteArray := Id.run do
  let padded := sha256Pad msg
  let mut state := sha256H0
  for b in [0:(padded.size / 64)] do
    state := sha256Compress state padded (b * 64)
  let mut out : ByteArray := ByteArray.empty
  for w in state do
    out := out.push (w >>> 24).toUInt8
    out := out.push (w >>> 16).toUInt8
    out := out.push (w >>> 8).toUInt8
    out := out.push w.toUInt8
  return out

def hexOfByteArray (bs : ByteArray) : String := Id.run do
  let digits : Array Char := #['0','1','2','3','4','5','6','7','8','9','a','b','c','d','e','f']
  let mut s := ""
  for b in bs do
    let hi := (b.toNat >>> 4) &&& 0xf
    let lo := b.toNat &&& 0xf
    s := s.push digits[hi]! |>.push digits[lo]!
  return s

/-- Lowercase hex SHA-256 digest of raw bytes (FIPS 180-4). -/
def sha256HexBytes (bs : ByteArray) : String := hexOfByteArray (sha256Bytes bs)

def sha256Hex (s : String) : String := sha256HexBytes s.toUTF8

private def repeatStr (c : Char) (n : Nat) : String :=
  (List.replicate n c).foldl (fun s ch => s.push ch) ""

/-- Five reference vectors: three published FIPS 180-4 vectors plus 56- and 64-byte boundary vectors. -/
def sha256Vectors : Array (String × String) := #[
  ("", "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"),
  ("abc", "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"),
  ("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq",
    "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1"),
  (repeatStr 'a' 56, "b35439a4ac6f0948b6d6f9e3c6af0f5f590ce20f1bde7090ef7970686ec6738a"),
  (repeatStr 'a' 64, "ffe054fe7ae0cb6dc65c3af9b61d5209f439851db43d0ba5997337df154668eb")
]

/-- Runtime assertion over all five SHA-256 vectors. -/
def sha256FipsVectorsOk : Bool :=
  sha256Vectors.all (fun (msg, expected) => sha256Hex msg == expected)

end Globus
