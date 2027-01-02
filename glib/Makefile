# GLib port for AmigaOS 4 (clib4). Installs into the SDK so irssi's
# configure finds it through PKG_CONFIG_LIBDIR (see Makefile build target).
# make -f Makefile.glibc

GLIB_MAJMIN=2.80
GLIB_VERSION=2.80.4
LIBC?=clib4
# true: GLib functions check their arguments, and warn about wrong ones
GLIB_CHECKS?=false

PKGNAME=glib-${GLIB_VERSION}
PREFIX=${SDK_PATH}/local/${LIBC}

all: build

download:
	@test -d ${PKGNAME} || { \
	echo "-> Download archive ${PKGNAME}" && \
	{ test -f ${PKGNAME}.tar.xz || curl -fsSL "https://download.gnome.org/sources/glib/${GLIB_MAJMIN}/${PKGNAME}.tar.xz" -o ${PKGNAME}.tar.xz; } && \
	echo "-> Extract archive" && \
	tar xJpf ${PKGNAME}.tar.xz && \
	patch -N -s -p0 < ./patch.diff; }

setup: download
	cd ${PKGNAME} && \
	PKG_CONFIG_LIBDIR=${PREFIX}/lib/pkgconfig meson setup build \
		--cross-file ../amigaos4-clib4-cross.txt \
		--prefix=${PREFIX} \
		--default-library=static \
		-Dtests=false -Dman-pages=disabled -Ddocumentation=false \
		-Dnls=disabled -Dlibmount=disabled -Dselinux=disabled \
		-Dxattr=false -Dsysprof=disabled -Dintrospection=disabled \
		-Dgtk_doc=false -Dglib_debug=disabled -Dglib_assert=false \
		-Dglib_checks=${GLIB_CHECKS}

build: setup
	cd ${PKGNAME} && ninja -C build

install:
	cd ${PKGNAME} && ninja -C build install

cleanbuild:
	@rm -rf ${PKGNAME}/build

cleanall:
	@echo "-> Remove archive and folder"
	@rm -rf ./${PKGNAME} ./${PKGNAME}.tar.xz
