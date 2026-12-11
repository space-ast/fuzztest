#ifndef FUZZTEST_COMMON_MSVC_COMPAT_H_
#define FUZZTEST_COMMON_MSVC_COMPAT_H_

// FuzzTest 的底层头文件用到了一些 GNU 的 __builtin_* 扩展
//（memcpy/memset/memcmp、 字节序翻转、clz/popcount、返回地址），
// MSVC 没有提供这些扩展
// 因此在 MSVC 下编译时，构建系统会强制包含本头文件，把它们映射到可移植的实现上
//
// 对 GCC/Clang 来说本头文件是空操作，所以可以在所有平台安全地强制包含

#if defined(_MSC_VER) && !defined(__clang__)

#include <cstdint>
#include <cstring>

#if defined(_M_X64) || defined(_M_IX86) || defined(_M_ARM64)
#include <intrin.h>
#endif

#define __attribute__(...) /* MSVC 不支持 */
#ifndef __LITTLE_ENDIAN__
#define __LITTLE_ENDIAN__
#endif

#define __builtin_memcpy ::memcpy
#define __builtin_memset ::memset
#define __builtin_memcmp ::memcmp

namespace fuzztest_msvc_compat {

constexpr uint16_t bswap16(uint16_t v) {
  return static_cast<uint16_t>((v << 8) | (v >> 8));
}

constexpr uint32_t bswap32(uint32_t v) {
  return ((v & 0x000000FFu) << 24) | ((v & 0x0000FF00u) << 8) |
         ((v & 0x00FF0000u) >> 8) | ((v & 0xFF000000u) >> 24);
}

constexpr uint64_t bswap64(uint64_t v) {
  return (static_cast<uint64_t>(bswap32(static_cast<uint32_t>(v))) << 32) |
         bswap32(static_cast<uint32_t>(v >> 32));
}

// 与 __builtin_clz(unsigned int) 语义一致：x 会先提升为 unsigned int
constexpr int clz32(uint32_t x) {
  int n = 32;
  while (x != 0) {
    --n;
    x >>= 1;
  }
  return n;
}

// 与 __builtin_popcount(unsigned int) 对应。
constexpr int popcount32(uint32_t x) {
  int n = 0;
  while (x != 0) {
    n += static_cast<int>(x & 1u);
    x >>= 1;
  }
  return n;
}

}  // namespace fuzztest_msvc_compat

#define __builtin_bswap16(v)            ::fuzztest_msvc_compat::bswap16(v)
#define __builtin_bswap32(v)            ::fuzztest_msvc_compat::bswap32(v)
#define __builtin_bswap64(v)            ::fuzztest_msvc_compat::bswap64(v)
#define __builtin_clz(v)                ::fuzztest_msvc_compat::clz32(v)
#define __builtin_popcount(v)           ::fuzztest_msvc_compat::popcount32(v)
#define __builtin_return_address(level) ::_ReturnAddress()

// fuzztest/internal/coverage.h 用到 GCC 原子加载写入内建函数
// Sanitizer coverage 只在 Clang 下可用，
// MSVC 下这些代码只会被编译、不会真正用于 fuzzing，用普通读写让代码编过即可
#ifndef __ATOMIC_RELAXED
#define __ATOMIC_RELAXED 0
#endif
#define __atomic_load_n(ptr, memorder) (*(ptr))
#define __atomic_store_n(ptr, val, memorder) (*(ptr) = (val))

#endif  // _MSC_VER && !__clang__

#endif  // FUZZTEST_COMMON_MSVC_COMPAT_H_
