# SPDX-License-Identifier: GPL-2.0
# Out-of-tree build for the CHUWI Hi10 Max camera modules.
#   make [KDIR=/lib/modules/<kver>/build]
#   make clean

KERNELRELEASE ?= $(shell uname -r)
KDIR ?= /lib/modules/$(KERNELRELEASE)/build
PWD := $(shell pwd)

obj-m += gc5035.o
gc5035-y := src/gc5035.o

obj-m += gc8034.o
gc8034-y := src/gc8034.o

obj-m += gcti_bridge.o
gcti_bridge-y := src/gcti_bridge.o

all:
	$(MAKE) -C $(KDIR) M=$(PWD) modules

clean:
	$(MAKE) -C $(KDIR) M=$(PWD) clean

.PHONY: all clean
