.DEFAULT_GOAL := help
.PHONY: help check install
export ADB_SERIAL

help:
	@printf '%s\n' \
	  'make check    Verify the APK, device and Nova; do not change the device.' \
	  'make install  Install SCR01 Nav, grant permissions and select Nova Home.' \
	  'Use ADB_SERIAL=<serial> when more than one device is connected.'

check:
	bash install.sh --check

install:
	bash install.sh
