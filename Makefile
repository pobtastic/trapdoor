# Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
SNAPSHOT = TrapDoor.z80
T2S = trapdoor.t2s

MK = $(SKOOLKIT_HOME)/tools/disassembly.mk
ifeq ($(wildcard $(MK)),)
	$(error $(MK): file not found)
endif
include $(MK)
