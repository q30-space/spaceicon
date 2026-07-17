# Copyright (C) 2025  pliski@q30.space
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

BIN_DIR     ?= bin
INSTALL_DIR ?= $(HOME)/.local/bin
# Sanitise git output to a safe charset. A crafted tag in an untrusted repo
# (git allows shell metacharacters like $() in ref names) would otherwise
# inject commands via the double-quoted ldflags string in the build recipe.
VERSION     ?= $(shell git describe --tags --always --dirty 2>/dev/null | tr -cd 'A-Za-z0-9._-' | grep . || echo dev)
COMMIT      ?= $(shell git rev-parse --short HEAD 2>/dev/null || echo unknown)
DATE        ?= $(shell date -u +%Y-%m-%dT%H:%M:%SZ)

# CGO_ENABLED=0 forces Go's pure-Go DNS resolver, producing a fully static
# binary with no libc dependency. This is required on NixOS (which has no
# /lib64/ld-linux-x86-64.so.2 at the standard FHS path) and makes the binary
# portable across Linux distributions.
CGO_ENABLED ?= 0
export CGO_ENABLED

LDFLAGS = -X main.version=$(VERSION) -X main.commit=$(COMMIT) -X main.date=$(DATE)

.PHONY: build install clean check-license

build:
	mkdir -p $(BIN_DIR)
	go build -ldflags "$(LDFLAGS)" -o $(BIN_DIR)/spaceicon ./cmd/spaceicon

install: build
	mkdir -p $(INSTALL_DIR)
	install -m 0755 $(BIN_DIR)/spaceicon $(INSTALL_DIR)/spaceicon

clean:
	rm -rf $(BIN_DIR)

check-license:
	./scripts/check-license-headers.sh
