local ffi = require "ffi"

ffi.cdef [[
  uint32_t syntax_objects_rattle_contains_base(
      const uint32_t *stack_ptr, size_t stack_len,
      const uint32_t *trans_map_ptr, size_t trans_map_len,
      uint32_t target, uint32_t check_trans);
  void syntax_objects_rattle_build_lut(
      const uint32_t *trans_map_ptr, size_t trans_map_len,
      uint32_t target, uint32_t check_trans,
      uint8_t *lut_ptr, size_t lut_len);
  uint32_t syntax_objects_rattle_contains_opt(
      const uint32_t *stack_ptr, size_t stack_len,
      const uint8_t *lut_ptr, size_t lut_len,
      const uint32_t *trans_map_ptr, size_t trans_map_len,
      uint32_t target, uint32_t check_trans);
]]

local so_path = arg[1] or "rattle_opt/build/libsyntax_objects_rattle.so"
local lib = ffi.load(so_path)

local trans = ffi.new("uint32_t[16]", { 0, 5, 2, 5, 4, 5, 10, 7, 10, 9, 10, 11, 12, 5, 14, 15 })
local lut = ffi.new("uint8_t[16]")
local stacks = {
  {},
  { 1 },
  { 2, 4 },
  { 0, 13, 7 },
  { 6, 8, 9 },
  { 15, 14, 12, 3 },
}

for target = 0, 15 do
  for check_trans = 0, 1 do
    lib.syntax_objects_rattle_build_lut(trans, 16, target, check_trans, lut, 16)
    for _, st in ipairs(stacks) do
      local sbuf = ffi.new("uint32_t[?]", math.max(1, #st), st)
      local b = lib.syntax_objects_rattle_contains_base(sbuf, #st, trans, 16, target, check_trans)
      local o = lib.syntax_objects_rattle_contains_opt(sbuf, #st, lut, 16, trans, 16, target, check_trans)
      assert(b == o, string.format("mismatch target=%d trans=%d", target, check_trans))
    end
  end
end
print("FFI PARITY PASS: syntax_objects rattle-base == rattle-opt across all 192 (target, check_trans, stack) combinations")
