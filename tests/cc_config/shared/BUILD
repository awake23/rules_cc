load("//cc:defs.bzl", "cc_config")

package(default_visibility = ["//visibility:public"])

cc_config(
    name = "common",
    srcs = ["common.cc"],
    defines = ["CC_CONFIG_PUBLIC=1"],
    local_defines = ["CC_CONFIG_COMMON=1"],
)

cc_config(
    name = "posix",
    srcs = ["posix.cc"],
    hdrs = ["include/event_config.h"],
    configs = [":common"],
    includes = ["include"],
    linkopts = ["-lm"],
    local_defines = ["CC_CONFIG_POSIX=1"],
)

cc_config(
    name = "platform",
    srcs = ["platform.cc"],
    configs = [":posix"],
    local_defines = ["CC_CONFIG_PLATFORM=1"],
)

cc_config(
    name = "arch",
    srcs = ["arch.cc"],
    configs = [":common"],
    local_defines = ["CC_CONFIG_ARCH=1"],
)

cc_config(
    name = "compiler",
    copts = ["-Wno-deprecated-declarations"],
    local_defines = ["CC_CONFIG_COMPILER=1"],
)

cc_config(
    name = "tracing",
    local_defines = ["CC_CONFIG_TRACING=1"],
)

cc_config(
    name = "test_settings",
    local_defines = ["CC_CONFIG_TEST=1"],
)
