CUSTOM_PLATFORM_VERSION := 17.2

# The version people see in Settings, raise it for every release
FALTU_VERSION := 1.0

CUSTOM_VERSION := $(CUSTOM_BUILD)-$(CUSTOM_PLATFORM_VERSION)
CUSTOM_VERSION_PROP := seventeen

# FALTU OS Platform Version
# {CUSTOM_BUILD_DATE} is expanded at build.prop generation time from BUILD_DATETIME_FILE
# so product config stays stable across builds and avoids Soong/Kati regeneration.
PRODUCT_PRODUCT_PROPERTIES += \
    ro.custom.build.date={CUSTOM_BUILD_DATE} \
    ro.custom.device=$(CUSTOM_BUILD) \
    ro.custom.faltu_version=$(FALTU_VERSION) \
    ro.custom.version=FaltuOS_$(CUSTOM_VERSION)-{CUSTOM_BUILD_DATE} \
    net.pixelos.version=$(CUSTOM_VERSION_PROP)

# The name that About phone shows as the maintainer of the device. Every build can have one.
# Set it in custom_<device>.mk of the device tree, above the line that inherits vendor/custom:
#   FALTU_MAINTAINER := Your Name
ifneq ($(strip $(FALTU_MAINTAINER)),)
PRODUCT_PRODUCT_PROPERTIES += \
    ro.custom.maintainer=$(subst $(subst ,, ),_,$(strip $(FALTU_MAINTAINER)))
endif

# Updater
ifeq ($(IS_OFFICIAL),true)
    PRODUCT_PRODUCT_PROPERTIES += \
        net.pixelos.build_type=ci
endif
