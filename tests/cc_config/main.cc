#include "event_config.h"

#ifndef CC_CONFIG_PUBLIC
#error "defines and includes from cc_config did not propagate"
#endif

#ifndef CC_CONFIG_TEST
#error "cc_test did not apply its configuration"
#endif

#ifndef CC_CONFIG_COMPILER
#error "the same compiler configuration was not reused by cc_test"
#endif

int main() { return cc_config_value() == 15 ? 0 : 1; }
