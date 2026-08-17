# Copyright 2026 The Bazel Authors. All rights reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

"""The cc_config rule."""

load("//cc/common:cc_config_info.bzl", "CcConfigInfo", "cc_config_info")
load("//cc/common:cc_helper_internal.bzl", "extensions")

def _cc_config_impl(ctx):
    item = struct(
        owner = ctx.label,
        srcs = ctx.attr.srcs,
        hdrs = ctx.attr.hdrs,
        textual_hdrs = ctx.attr.textual_hdrs,
        module_interfaces = ctx.attr.module_interfaces,
        includes = ctx.attr.includes,
        local_includes = ctx.attr.local_includes,
        defines = ctx.attr.defines,
        local_defines = ctx.attr.local_defines,
        copts = ctx.attr.copts,
        conlyopts = ctx.attr.conlyopts,
        cxxopts = ctx.attr.cxxopts,
        linkopts = ctx.attr.linkopts,
        additional_compiler_inputs = ctx.attr.additional_compiler_inputs,
        additional_linker_inputs = ctx.attr.additional_linker_inputs,
    )

    files = []
    for config in ctx.attr.configs:
        if DefaultInfo in config:
            files.append(config[DefaultInfo].files)
    for targets in [
        ctx.attr.srcs,
        ctx.attr.hdrs,
        ctx.attr.textual_hdrs,
        ctx.attr.module_interfaces,
        ctx.attr.additional_compiler_inputs,
        ctx.attr.additional_linker_inputs,
    ]:
        for target in targets:
            if DefaultInfo in target:
                files.append(target[DefaultInfo].files)

    return [
        cc_config_info(ctx.attr.configs, item),
        DefaultInfo(files = depset(transitive = files)),
        coverage_common.instrumented_files_info(
            ctx = ctx,
            source_attributes = ["srcs", "hdrs", "textual_hdrs", "module_interfaces"],
            dependency_attributes = ["configs"],
            extensions = (
                extensions.CC_SOURCE +
                extensions.C_SOURCE +
                extensions.CC_HEADER +
                extensions.ASSEMBLER_WITH_C_PREPROCESSOR +
                extensions.ASSEMBLER
            ),
        ),
    ]

cc_config = rule(
    implementation = _cc_config_impl,
    doc = """Declares a reusable collection of target-level C/C++ attributes.

Configurations may inherit other configurations through `configs`. Consumers combine
them through their own configurable `configs` attribute. Inherited configurations are
applied before the configuration's direct values and are de-duplicated by label.
""",
    attrs = {
        "configs": attr.label_list(providers = [CcConfigInfo]),
        "srcs": attr.label_list(
            allow_files = True,
            flags = ["DIRECT_COMPILE_TIME_INPUT"],
        ),
        "hdrs": attr.label_list(
            allow_files = True,
            flags = ["ORDER_INDEPENDENT", "DIRECT_COMPILE_TIME_INPUT"],
        ),
        "textual_hdrs": attr.label_list(
            allow_files = True,
            flags = ["ORDER_INDEPENDENT", "DIRECT_COMPILE_TIME_INPUT"],
        ),
        "module_interfaces": attr.label_list(allow_files = True),
        "includes": attr.string_list(),
        "local_includes": attr.string_list(),
        "defines": attr.string_list(),
        "local_defines": attr.string_list(),
        "copts": attr.string_list(),
        "conlyopts": attr.string_list(),
        "cxxopts": attr.string_list(),
        "linkopts": attr.string_list(),
        "additional_compiler_inputs": attr.label_list(
            allow_files = True,
            flags = ["ORDER_INDEPENDENT", "DIRECT_COMPILE_TIME_INPUT"],
        ),
        "additional_linker_inputs": attr.label_list(
            allow_files = True,
            flags = ["ORDER_INDEPENDENT", "DIRECT_COMPILE_TIME_INPUT"],
        ),
    },
    provides = [CcConfigInfo],
)
