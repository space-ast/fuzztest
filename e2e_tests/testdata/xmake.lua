-- 独立编译各个示例
local examples = {
    "unit_test_and_fuzz_tests.cc",
    "dynamically_registered_fuzz_tests.cc",
    "fuzz_tests_for_corpus_database_testing.cc",
    "fuzz_tests_with_invalid_seeds.cc",
    "fuzz_test_without_init_fuzztest.cc",
    -- 以下源文件依赖 protobuf / flatbuffers / POSIX 头，当前 xmake 配置没有这些依赖：
    --   fuzz_tests_for_functional_testing.cc
    --   fuzz_tests_for_microbenchmarking.cc
    --   fuzz_tests_using_googletest.cc
    --   fuzz_tests_with_proto_inputs.cc
    --   llvm_fuzzer_with_custom_mutator.cc（libFuzzer 兼容模式）
}


for _, source in ipairs(examples) do
    local name = path.basename(source)
    target(name)
        set_kind("binary")
        set_default(false)
        add_files(source)
        add_deps("fuzztest")
    target_end()
end
