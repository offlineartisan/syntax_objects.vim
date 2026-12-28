#ifndef SYNTAX_OBJECTS_RATTLE_H
#define SYNTAX_OBJECTS_RATTLE_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Direct per-cell synstack membership check against target group ID (with optional trans_map). */
uint32_t syntax_objects_rattle_contains_base(
    const uint32_t *stack_ptr, size_t stack_len,
    const uint32_t *trans_map_ptr, size_t trans_map_len,
    uint32_t target, uint32_t check_trans);

/* Populate memoized synID -> {0,1} LUT of length trans_map_len. */
void syntax_objects_rattle_build_lut(
    const uint32_t *trans_map_ptr, size_t trans_map_len,
    uint32_t target, uint32_t check_trans,
    uint8_t *lut_ptr, size_t lut_len);

/* Cached O(1)-per-synID synstack membership check using lut from build_lut. */
uint32_t syntax_objects_rattle_contains_opt(
    const uint32_t *stack_ptr, size_t stack_len,
    const uint8_t *lut_ptr, size_t lut_len,
    const uint32_t *trans_map_ptr, size_t trans_map_len,
    uint32_t target, uint32_t check_trans);

#ifdef __cplusplus
}
#endif

#endif /* SYNTAX_OBJECTS_RATTLE_H */
