# Matching build of the PR1.3 binaries of this package from the source in ..
#
#   make T=<target>           compile and link one target from targets/<target>.mk
#   make T=<target> check     compare code, data, strings and the link with the original
#   make all-targets          both of the above for every target
#
# The originals are copied from $(PKGS) into original/ (see original/README).
# Toolchain: the Harmattan Madde CodeSourcery 2009q3 gcc 4.4.1 (hard-float, armv7-a, neon).
MADDE    ?= $(HOME)/QtSDK/Madde
TC       ?= $(MADDE)/toolchains/arm-2009q3-67-arm-none-linux-gnueabi-x86_64-unknown-linux-gnu/arm-2009q3-67/bin/arm-none-linux-gnueabi-
SYSROOT  ?= $(MADDE)/sysroots/harmattan_sysroot_10.2011.34-1_slim
QTTOOLS  ?= $(MADDE)/tools/qt-tools_linux_2011-10-07_x86-64_qt4.7.4_mt0.22.12/bin
PKGS     ?= $(HOME)/MeeGo/settings-targets/pkg
LIBDIRS  ?= $(HOME)/MeeGo/pr13-baselibs/usr/lib $(HOME)/MeeGo/pr13-baselibs/lib $(wildcard $(PKGS)/*/usr/lib) \
            $(HOME)/MeeGo/arm-qemu-rm680-chroot/lib $(HOME)/MeeGo/arm-qemu-rm680-chroot/usr/lib $(SYSROOT)/usr/lib
MTHDRS   ?= $(HOME)/MeeGo/meegotouchhome-pr13/match/meegotouch
CXX      := $(TC)g++
TARGETS  := $(basename $(notdir $(wildcard targets/*.mk)))
TOP      := $(abspath ..)
Q        := $(SYSROOT)/usr/include/qt4
I        := $(SYSROOT)/usr/include

all-targets:
	for t in $(TARGETS); do $(MAKE) T=$$t link check || exit 1; done

ifdef T
include targets/$(T).mk
B        := build/$(T)
ORIG     := original/$(NAME)
OUT      := $(B)/$(NAME)
# without -fno-strict-overflow QMap::remove() comes out different
OPT      ?= -O2 -fno-omit-frame-pointer -fno-strict-overflow -g
qtinc     = Qt$(subst declarative,Declarative,$(subst network,Network,$(subst xml,Xml,$(subst dbus,DBus,$(subst gui,Gui,$(subst core,Core,$(1)))))))
CXXFLAGS := --sysroot=$(SYSROOT) -pipe $(OPT) $(CODEGEN) -Wall -W -Wno-psabi
# CONFIG += debug packages (QTDEBUG = 1) keep Q_ASSERT and the file:line strings of connect()
CXXDEFS  := -D_REENTRANT $(if $(QTDEBUG),,-DQT_NO_DEBUG) -DQT_SHARED $(foreach m,$(QTMODS),-DQT_$(shell echo $(m) | tr a-z A-Z)_LIB) $(DEFS)
INCLUDES := $(addprefix -I$(TOP)/,$(SRCDIRS) $(INCDIRS)) -I$(CURDIR)/gen -I$(CURDIR)/gen/service_interface -I$(CURDIR)/$(B)/moc $(INCS) -I$(MTHDRS) \
            -I$(Q) $(foreach m,$(QTMODS),-I$(Q)/$(call qtinc,$(m))) -I$(I)
vpath %.cpp $(addprefix ../,$(SRCDIRS)) gen gen/service_interface
vpath %.h $(addprefix ../,$(SRCDIRS)) gen gen/service_interface
OBJS     := $(UNITS:%=$(B)/%.o)
MOCOBJS  := $(filter $(B)/moc_% $(B)/gen_%,$(OBJS))
HDRS     := Makefile $(wildcard *.mk) targets/$(T).mk $(wildcard $(SRCDIRS:%=../%/*.h) gen/*.h gen/*/*.h) $(STYLES:%=$(B)/moc/gen_%data.h)

link: $(OUT)
objs: $(OBJS)
$(filter-out $(MOCOBJS),$(OBJS)): $(B)/%.o: %.cpp $(HDRS)
	@mkdir -p $(B)
	cd $(if $(filter ../%,$<),../$(ROOT),gen) && $(CXX) -c $(CXXFLAGS) $(XFLAGS_$*) $(CXXDEFS) $(INCLUDES) -o $(CURDIR)/$@ $(patsubst ../%,$(UP)%,$(patsubst ../$(ROOT)/%,%,$(patsubst gen/%,%,$<)))
$(MOCOBJS): $(B)/%.o: $(B)/moc/%.cpp $(HDRS)
	$(CXX) -c $(CXXFLAGS) $(CXXDEFS) $(INCLUDES) -o $@ $<
# style and model headers go through mmoc and mgen as in the qmake build
$(STYLES:%=$(B)/moc/moc_%.cpp): $(B)/moc/moc_%.cpp: %.h
	@mkdir -p $(B)/moc
	cd $(dir $<) && $(QTTOOLS)/mmoc.pl $(CXXDEFS) $(INCLUDES) $(notdir $<) -o $(CURDIR)/$@
$(B)/moc/gen_%data.cpp $(B)/moc/gen_%data.h: %.h
	@mkdir -p $(B)/moc
	cd $(dir $<) && $(QTTOOLS)/mgen $(if $(findstring style.h,$<),--style,--model) $(notdir $<) $(CURDIR)/$(B)/moc/
$(B)/moc/moc_%.cpp: %.h
	@mkdir -p $(B)/moc
	cd $(dir $<) && $(QTTOOLS)/moc $(CXXDEFS) $(INCLUDES) $(notdir $<) -o $(CURDIR)/$@

# ROOT is the directory of the .pro file: gcc has to see the source names that qmake used.
# UP leads from there to the top.
ROOT     ?= $(firstword $(SRCDIRS))
UP       ?= ../

# objects in the .text order of the original, libraries in its NEEDED order
$(OUT): $(OBJS) tools/linklibs.py $(ORIG)
	$(CXX) --sysroot=$(SYSROOT) $(LDKIND) -Wl,--allow-shlib-undefined -o $@ $(OBJS) \
	  $$(python3 tools/linklibs.py $(ORIG) $(B)/linklibs $(LIBDIRS)) -L$(SYSROOT)/usr/lib $(foreach d,$(LIBDIRS),-Wl,-rpath-link,$(d))
$(ORIG):
	cp $$(find $(PKGS) -type f -name $(NAME)) $@
check: $(OUT)
	python3 tools/relcmp.py $(ORIG) $(OUT) $(V)
	python3 tools/cmplib.py $(ORIG) $(OUT) $(LIBDIRS)
	python3 tools/mocdata.py $(ORIG) $(OUT)
endif
.PHONY: all-targets link objs check
.PRECIOUS: %.cpp %.h
