# Composable target-level C/C++ configurations

`cc_config` groups related C/C++ target attributes so they can be inherited,
selected independently, and reused by more than one target or package. This API
requires Bazel 9.0.0 or newer.

Load it together with the C++ rules:

```starlark
load("@rules_cc//cc:defs.bzl", "cc_config", "cc_library")
```

## Declaring and composing configurations

A configuration can inherit other configurations through `configs`. Inherited
configurations are applied before the configuration's own values. If the same
configuration is reachable more than once, it is applied once, so diamond-shaped
inheritance does not duplicate flags or inputs.

```starlark
cc_config(
    name = "common",
    local_defines = ["EVENT_LOOP_BUILD=1"],
)

cc_config(
    name = "posix",
    configs = [":common"],
    srcs = ["platform/posix.c"],
    hdrs = ["config/posix.h"],
    includes = ["config"],
    local_defines = ["USE_POSIX_API=1"],
)

cc_config(
    name = "linux",
    configs = [":posix"],
    srcs = ["platform/epoll.c"],
    local_defines = ["USE_EPOLL=1"],
)

cc_config(
    name = "arm64",
    srcs = ["arch/arm64.c"],
)

cc_config(
    name = "tracing",
    local_defines = ["ENABLE_TRACING=1"],
)

cc_library(
    name = "event_loop",
    srcs = ["event_loop.c"],
    configs = (
        select({
            "@platforms//os:linux": [":linux"],
            "//conditions:default": [":posix"],
        }) +
        select({
            "@platforms//cpu:arm64": [":arm64"],
            "//conditions:default": [],
        }) +
        select({
            ":tracing_enabled": [":tracing"],
            "//conditions:default": [],
        })
    ),
)
```

Each `select()` controls one dimension, so adding a feature does not require
creating OS-by-CPU-by-compiler-by-feature combination targets. A configuration
may still inherit a combination-specific configuration when two dimensions
really interact.

## Supported attributes

`cc_config` supports these reusable C/C++ properties:

- Inputs: `srcs`, `hdrs`, `textual_hdrs`, `module_interfaces`,
  `additional_compiler_inputs`, and `additional_linker_inputs`.
- Include paths and macros: `includes`, `local_includes`, `defines`, and
  `local_defines`.
- Flags: `copts`, `conlyopts`, `cxxopts`, and `linkopts`.

`configs` is available on `cc_library`, `cc_binary`, and `cc_test`. Public and
textual headers only have their original meaning on `cc_library`; applying a
configuration that sets `hdrs` or `textual_hdrs` to `cc_binary` or `cc_test` is
an analysis error. Rules such as `cc_import` and `cc_static_library` do not
compile source files with this shared attribute set and therefore do not expose
`configs`.

Target attributes are kept first, followed by selected configurations in list
order. Every contributed attribute retains its normal C++ semantics: for
example, `defines` and `includes` propagate to dependents, while
`local_defines`, `local_includes`, and `copts` remain local to the consuming
target.

Relative `includes` and `local_includes` entries are resolved from the package
that declares the `cc_config`, not the consuming target's package. Label-valued
inputs likewise retain the configuration's package context. This makes a
configuration safe to publish and reuse from another package.
