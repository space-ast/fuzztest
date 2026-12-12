-- 添加本地包仓库
add_repositories("fuzztest-repo repo")

-- 添加第三方库
add_requires("abseil")
add_requires("gtest")
add_requires("fuzztest-re2", {alias = "re2"})

-- 设置构建目录
set_config("builddir", "build-xm")

-- 设置 C++ 标准
set_languages("c++17")

if is_plat("windows") then
    -- MSVC 没有 GNU 的 __builtin_* 扩展和 __attribute__，故加一个兼容头
    add_forceincludes("common/msvc_compat.h")
    -- MSVC / clang-cl：源码是 UTF-8，且需要正确的 __cplusplus
    add_cxflags("/utf-8", "/Zc:__cplusplus")
    -- NOMINMAX：避免 min/max 宏破坏 std::min/std::max
    add_defines("_CRT_SECURE_NO_WARNINGS", "NOMINMAX", "WIN32_LEAN_AND_MEAN")
elseif is_plat("mingw") then
    -- MinGW 也直接 include <windows.h>，同样需要 NOMINMAX
    add_defines("NOMINMAX", "WIN32_LEAN_AND_MEAN")
end


target("fuzztest")
    set_kind("static")
    add_includedirs(".", {public = true})
    add_defines("CENTIPEDE_DISABLE_RIEGELI")
    add_packages("abseil", "gtest", "re2", {public = true})
    if is_plat("windows") then
        add_ldflags("/INCLUDE:main")
    elseif is_plat("mingw") then
        -- MinGW 下 abseil 依赖 winpthreads
        add_syslinks("pthread")
    end
    -- 添加公共头文件
    add_headerfiles("(fuzztest/**.h)")
    add_headerfiles("(common/**.h)")
    add_headerfiles("(framework_shared/**.h)")

    -- common：删掉测试辅助
    add_files("common/**.cc")
    remove_files("common/test_util.cc")
    remove_files("common/**_test.cc")

    -- framework_shared：只留 crash_reporting.cc
    add_files("framework_shared/**.cc")
    remove_files("framework_shared/sancov_runtime.cc")
    remove_files("framework_shared/**_test.cc")
    remove_files("framework_shared/internal/**")                          -- 会与 coverage.cc 的 __sanitizer_cov_* 冲突

    -- fuzztest：公共库 + internal + domains
    add_files("fuzztest/**.cc")
    add_files("fuzztest/fuzztest_gtest_main.cc")                          -- 提供 main 入口
    remove_files("fuzztest/**_test.cc")
    remove_files("fuzztest/internal/centipede_adaptor.cc")                -- 需要 FUZZTEST_USE_CENTIPEDE
    remove_files("fuzztest/internal/domains/flatbuffers_domain_impl.cc")  -- 可选功能
    remove_files("fuzztest/llvm_fuzzer_main.cc")                          -- 兼容模式需要
    remove_files("fuzztest/llvm_fuzzer_wrapper.cc")
target_end()

includes("codelab")                 -- 教程示例
includes("e2e_tests/testdata")      -- 测试项目
