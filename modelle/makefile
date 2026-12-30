NAME = SCMBILD
DESCRIPTION = "SCM-Modelle"
COMPRESSED = NO
ARCHIVED = YES
PREFER_OS_LIBC = NO
CFLAGS = -Wall -Wextra -Oz -DMODELLE -I../c-programm/src
# Anzeige und Geraeteschicht gemeinsam mit SCMPRO; font.c kommt aus ../c-programm/tools/font.py
EXTRA_C_SOURCES = ../c-programm/src/ui.c ../c-programm/src/plat_ce.c
EXTRA_PREASM_SOURCES = ../c-programm/src/blit.S
include $(shell cedev-config --makefile)
