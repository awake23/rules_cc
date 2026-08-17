load("//cc:defs.bzl", "cc_binary", "cc_library", "cc_test")

cc_library(
    name = "configured_library",
    srcs = ["event.cc"],
    configs = (
        select({"//conditions:default": ["//tests/cc_config/shared:platform"]}) +
        select({"//conditions:default": ["//tests/cc_config/shared:arch"]}) +
        select({"//conditions:default": ["//tests/cc_config/shared:compiler"]}) +
        select({"//conditions:default": ["//tests/cc_config/shared:tracing"]})
    ),
    local_defines = ["CC_CONFIG_DIRECT=1"],
)

cc_test(
    name = "cc_config_test",
    srcs = ["main.cc"],
    configs = [
        "//tests/cc_config/shared:compiler",
        "//tests/cc_config/shared:test_settings",
    ],
    deps = [":configured_library"],
)

cc_binary(
    name = "cc_config_binary",
    srcs = ["main.cc"],
    configs = [
        "//tests/cc_config/shared:compiler",
        "//tests/cc_config/shared:test_settings",
    ],
    deps = [":configured_library"],
)
