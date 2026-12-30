# Builds the executables of Dune II from source and checks each against the
# SHA-256 of the original (checksums.sha256). See README.md.
#
#   DOS_TOOLCHAIN   folder that holds BC/, Borland C++ 3.1 (default: toolchain/)
#   DOSBOX          the emulator (default: dosbox)
PYTHON ?= python3
export DOS_TOOLCHAIN DOSBOX

.PHONY: all dune2-v1.0 dune2-v1.07 setup-v1.0 no-questions-v1.0 no-questions-v1.07 clean
# One target after the other: each already uses most of the processors.
.NOTPARALLEL:

all: dune2-v1.0 dune2-v1.07 setup-v1.0

dune2-v1.0 dune2-v1.07: dune2-%:
	$(PYTHON) tools/build_dune2.py $*

setup-v1.0:
	$(PYTHON) tools/build_setup.py

# The game without the questions about the printed manual. Not the original.
no-questions-v1.0 no-questions-v1.07: no-questions-%:
	$(PYTHON) tools/build_dune2.py $* --define NO_MANUAL_QUESTIONS

clean:
	rm -rf build
