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

"""Provider and helpers for composable target-level C/C++ configurations."""

CC_CONFIG_ATTRS = [
    "srcs",
    "hdrs",
    "textual_hdrs",
    "module_interfaces",
    "includes",
    "local_includes",
    "defines",
    "local_defines",
    "copts",
    "conlyopts",
    "cxxopts",
    "linkopts",
    "additional_compiler_inputs",
    "additional_linker_inputs",
]

CcConfigInfo = provider(
    doc = "A reusable collection of target-level C/C++ attributes.",
    fields = {
        "items": "Direct configuration items in inheritance order.",
    },
)

def _unique_config_items(configs):
    result = []
    seen = {}
    for config in configs:
        for item in config[CcConfigInfo].items:
            if item.owner not in seen:
                seen[item.owner] = None
                result.append(item)
    return result

def cc_config_info(configs, item):
    """Constructs CcConfigInfo while de-duplicating inherited configurations."""
    items = _unique_config_items(configs)
    items.append(item)
    return CcConfigInfo(items = items)

def get_cc_config_items(ctx):
    """Returns selected configuration items in stable, de-duplicated order."""
    return _unique_config_items(getattr(ctx.attr, "configs", []))

def get_configured_attr(ctx, attr_name):
    """Returns a list attribute followed by values contributed by configurations."""
    result = list(getattr(ctx.attr, attr_name, []))
    for item in get_cc_config_items(ctx):
        result.extend(getattr(item, attr_name))
    return result

def get_configured_attr_with_owner(ctx, attr_name):
    """Returns string values paired with the label whose package owns each value."""
    result = [struct(value = value, owner = ctx.label) for value in getattr(ctx.attr, attr_name, [])]
    for item in get_cc_config_items(ctx):
        result.extend([struct(value = value, owner = item.owner) for value in getattr(item, attr_name)])
    return result

def get_configured_files(ctx, attr_name):
    """Returns files from a label-list attribute and selected configurations."""
    files = []
    for target in get_configured_attr(ctx, attr_name):
        if DefaultInfo in target:
            files.extend(target[DefaultInfo].files.to_list())
    return files

def validate_cc_config_attrs(ctx, supported_attrs):
    """Rejects configuration properties that the consuming rule cannot preserve."""
    supported = {name: None for name in supported_attrs}
    for item in get_cc_config_items(ctx):
        for attr_name in CC_CONFIG_ATTRS:
            if attr_name not in supported and len(getattr(item, attr_name)) > 0:
                fail(
                    "configuration '{}' sets '{}', which is not supported by target '{}'".format(
                        item.owner,
                        attr_name,
                        ctx.label,
                    ),
                    attr = "configs",
                )
