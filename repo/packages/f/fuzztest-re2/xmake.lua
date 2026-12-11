-- 带内部头文件的 re2 包
-- 该包继承官方的 re2 包配置，只在官方安装完成之后补装缺失的内部头文件

package("fuzztest-re2")
    set_base("re2")
    -- 官方 re2 包把 abseil 限制在 <=20260107.0，这里重新声明以去掉版本上限。
    add_deps("abseil")
    -- MinGW 下 abseil 依赖 winpthreads，链接时需要 pthread。
    if is_plat("mingw") then
        add_syslinks("pthread")
    end

    on_install(function (package)
        -- cmake 安装过程中会切换工作目录，先记下源码根目录
        local srcdir = os.curdir()

        -- 直接执行官方 re2 包的安装脚本（cmake 构建 + 安装公开头文件）
        package:base():script("install")(package)

        -- 补装内部头文件
        local includedir = path.join(package:installdir(), "include")
        local re2dir = path.join(includedir, "re2")
        local utildir = path.join(includedir, "util")
        os.mkdir(re2dir)
        os.mkdir(utildir)
        for _, header in ipairs(os.files(path.join(srcdir, "re2/*.h"))) do
            os.cp(header, re2dir)
        end
        for _, header in ipairs(os.files(path.join(srcdir, "util/*.h"))) do
            os.cp(header, utildir)
        end
    end)

    -- 确保公开头和内部头都能被包含并编译
    on_test(function (package)
        assert(package:check_cxxsnippets({ test = [[
            #include "re2/re2.h"
            #include "re2/prog.h"
            #include "re2/regexp.h"
            void test() {
                re2::Regexp* re = re2::Regexp::Parse("a+", re2::Regexp::LikePerl, nullptr);
                if (re) re->Decref();
            }
        ]] }, { configs = { languages = "c++17" } }))
    end)
