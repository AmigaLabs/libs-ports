# Set the libc to be used with the LIBC argument
# possible values newlib, clib2, clib4
# make LIBC=clib4
# 

LIB_VERSION=2.1
LIBC?=newlib
# Host compiler must produce 32-bit binaries (buildvm): gcc -m32 if it works, else ~/m32/hcc.
HOST_CC_OK=$(shell echo 'int main(void){return 0;}' | gcc -m32 -x c - -o /dev/null 2>/dev/null && echo ok)
ifeq ($(HOST_CC_OK),ok)
HOST_CC?=gcc -m32
else
HOST_CC?=$(HOME)/m32/hcc
endif

PKGNAME=luajit-${LIB_VERSION}

include ../_common/help.mk
include ../_common/checks.mk

.PHONY: download
download:

	@echo "${CCPINK}${CCBOLD}\n-> Cloning sdl2 repository ${PKGNAME}\n${CCEND}"
	@git clone https://luajit.org/git/luajit.git ${PKGNAME}

#####################################################################
##@ Build

.PHONY: init
init: download patch
	@rm -rf ${PKGNAME}/.git

.PHONY: patch
patch:
	@echo "${CCPINK}${CCBOLD}\n-> Apply the patches\n${CCEND}"
	@patch -sf -p0 < ./patch-${LIB_VERSION}.diff

.PHONY: build
build: # Build with specified LIBC=(newlib|clib2|clib4)
	@echo 'int main(void){return 0;}' | $(HOST_CC) -x c - -o /dev/null 2>/dev/null || { \
		echo "ERROR: HOST_CC='$(HOST_CC)' cannot build 32-bit host tools (buildvm)."; \
		echo "Install gcc-multilib, or run: make <target> HOST_CC=<32-bit capable compiler>"; exit 1; }
	@echo "${CCPINK}${CCBOLD}\n-> Building ${LIBC} based libraries...\n${CCEND}"
	@make -C ${PKGNAME}/src \
		CROSS="ppc-amigaos-" CC="gcc" HOST_CC="${HOST_CC}" TARGET_SYS=AmigaOS \
		TARGET_FLAGS="-mcrt=${LIBC} -std=gnu99 -D__USE_INLINE__" \
		XCFLAGS="-DLUAJIT_NUMMODE=1 -DLUAJIT_DISABLE_PROFILE" \
		BUILDMODE=static \
		-j 1
# 		$(shell nproc)

# Tests: needs a RADRunner server on the Amiga/QEMU (RADRunner SERVER PORT <n>)
RAD_HOST?=host.docker.internal
RAD_PORT?=8088

.PHONY: test
test: ## Build (LIBC=...), send luajit + tests/*.lua via RADRunner and run them (RAD_HOST, RAD_PORT)
	@$(MAKE) build LIBC=$(LIBC)
	@echo "${CCPINK}${CCBOLD}\n-> Running tests on $(RAD_HOST):$(RAD_PORT) ($(LIBC))\n${CCEND}"
	@printf 'send ${PKGNAME}/src/luajit\nsend tests/smoke.lua\nsend tests/bench.lua\nexecute "luajit smoke.lua"\nexecute "luajit bench.lua"\n' > .test.rad
	@RADRunner $(RAD_HOST) PORT $(RAD_PORT) SCRIPT .test.rad; r=$$?; rm -f .test.rad; exit $$r

.PHONY: newlib clib2 clib4
newlib: ## Build using newlib crt and prepares the files for packaging
	@make build LIBC=$@
	@make package LIBC=$@
clib2: ## Build using clib2 crt and prepares the files for packaging
	@make build LIBC=$@
	@make package LIBC=$@
clib4: ## Build using clib4 crt and prepares the files for packaging
	@make build LIBC=$@
	@make package LIBC=$@

#####################################################################
##@ Clean

.PHONY: clean
clean: ## Clean the latest build
	@echo "${CCPINK}${CCBOLD}\n-> Clean the build folder\n${CCEND}"
	@make -C ${PKGNAME}/src clean

.PHONY: cleanall
cleanall: ## Clean the downloaded files and folders
	@echo "${CCPINK}${CCBOLD}\n-> Remove archive and folders\n${CCEND}"
	@rm -rf ./${PKGNAME}.tar.gz ./${PKGNAME} ./SDK

#####################################################################
##@ Release

.PHONY: release
release: release-init ## Build and create the release
	@$(MAKE) clean
	@$(MAKE) newlib
	@$(MAKE) clean
	@$(MAKE) clib4
	@$(MAKE) clean
	@$(MAKE) archive

.PHONY: release-init
release-init: ## Prepare the re folders
	@echo "${CCPINK}${CCBOLD}\n-> Clear previous release folders...\n${CCEND}"
	@rm -rf ./SDK
	@echo "-> Create release folders..."
	@mkdir -p ./SDK/local/common/include/luajit \
			./SDK/local/Documentation/luajit
	@cp -r ${PKGNAME}/doc ./SDK/local/Documentation/luajit/
	@cp ${PKGNAME}/COPYRIGHT ./SDK/local/Documentation/luajit/
	@cp ${PKGNAME}/README* ./SDK/local/Documentation/luajit/

.PHONY: package
package:
	@echo "${CCPINK}${CCBOLD}\n-> Packaging ${LIBC} based libraries...\n${CCEND}"
	@mkdir -p ./SDK/local/${LIBC}/lib \
			./SDK/local/${LIBC}/bin \
			./SDK/local/common/lua/jit
	@cp ./${PKGNAME}/src/libluajit.a ./SDK/local/${LIBC}/lib/libluajit.a
	@cp ./${PKGNAME}/src/luajit \
		./SDK/local/${LIBC}/bin/luajit
	@mkdir -p ./SDK/local/common/include/luajit
	@cp ./${PKGNAME}/src/lauxlib.h ./${PKGNAME}/src/lua.h \
		./${PKGNAME}/src/lua.hpp ./${PKGNAME}/src/luaconf.h \
		./${PKGNAME}/src/lualib.h ./${PKGNAME}/src/luajit.h \
		./SDK/local/common/include/luajit/
	@cp ./${PKGNAME}/src/jit/bc.lua ./${PKGNAME}/src/jit/bcsave.lua \
		./${PKGNAME}/src/jit/dis_ppc.lua ./${PKGNAME}/src/jit/dump.lua \
		./${PKGNAME}/src/jit/p.lua ./${PKGNAME}/src/jit/v.lua \
		./${PKGNAME}/src/jit/zone.lua ./SDK/local/common/lua/jit/
	@cp ./${PKGNAME}/src/jit/vmdef.lua ./SDK/local/common/lua/jit/vmdef.lua

.PHONY: archive
archive: ## Create the release archive
	@echo "${CCPINK}${CCBOLD}\n-> Creating the lha release file...\n${CCEND}"
	@rm -f ./${PKGNAME}.lha
	@lha aq ./${PKGNAME}.lha ./SDK/ ./AutoInstall
