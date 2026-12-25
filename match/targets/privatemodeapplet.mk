# what debian/rules and privatemodeapplet.pro give
NAME    := libprivatemodeapplet.so
LDKIND  := -shared
CODEGEN := -fPIC
QTMODS  := core gui dbus
SRCDIRS := src/privatemodeapplet
UNITS   := privatemodeapplet privatemodebrief moc_privatemodeapplet moc_privatemodebrief
# libduicontrolpanel 0.14.7.1 headers from the source: the SDK ones are older
DCPSRC  ?= $(HOME)/MeeGo/duicontrolpanel-pr13
INCS     = $(addprefix -I$(DCPSRC)/lib/src/,include appletdb widget) -I$(I)/duicontrolpanel
DEFS     = -DQT_PLUGIN '-DM_LIBRARY_NAME="libprivatemodeapplet"'
