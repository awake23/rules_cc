#include "event_config.h"

#if !defined(CC_CONFIG_COMMON) || !defined(CC_CONFIG_POSIX) || \
    !defined(CC_CONFIG_PLATFORM) || !defined(CC_CONFIG_ARCH) || \
    !defined(CC_CONFIG_COMPILER) || !defined(CC_CONFIG_TRACING) || \
    !defined(CC_CONFIG_DIRECT)
#error "one or more composed configurations were not applied"
#endif

int cc_config_common_value();
int cc_config_posix_value();
int cc_config_platform_value();
int cc_config_arch_value();

int cc_config_value() {
  return cc_config_common_value() + cc_config_posix_value() +
         cc_config_platform_value() + cc_config_arch_value();
}
