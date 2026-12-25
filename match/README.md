# Matching build of duicontrolpanel-privatemodeapplet 1.3.2-1+0m8 (Harmattan PR1.3)

The applet comes from the `system-ui` source package. This branch starts at the upstream tag
1.3.2-1, and `src/privatemodeapplet` is not changed. Built with the Madde gcc 4.4.1 it gives the
same code and `.rodata` as the binary on the N9. Other parts of system-ui are not built here.

    make all-targets                                # build and compare
    make T=privatemodeapplet check V=-v             # compare again, with details

Flags: `-O2 -fno-omit-frame-pointer -fno-strict-overflow -fPIC`, no `--as-needed`. The headers of
libduicontrolpanel are taken from `../duicontrolpanel-pr13` (`DCPSRC`).

The C start-up code comes from another build of the toolchain (28 bytes in `.text`). Nothing here
was run on a device.

Needed next to this repo, all settable on the make command line: the Madde SDK (`MADDE`), the
extracted PR1.3 packages (`PKGS`), the libraries to link with (`LIBDIRS`) and the headers of
libmeegotouch 0.25.10-1 (`MTHDRS`, made by `match/meegotouch-headers.sh` in meegotouchhome-pr13).
