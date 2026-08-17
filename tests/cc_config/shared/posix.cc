#include "event_config.h"

#ifndef CC_CONFIG_POSIX
#error "inherited POSIX configuration was not applied"
#endif

int cc_config_posix_value() { return 2; }
