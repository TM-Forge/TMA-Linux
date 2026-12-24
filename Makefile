SHELL := /bin/bash
.DEFAULT_GOAL := all
.PHONY: all deps setup build package run clean distclean
all:
	./build.sh
deps:
	./build.sh deps
setup:
	./build.sh setup
build:
	./build.sh build
package:
	./build.sh package
run:
	./build.sh run
clean:
	./build.sh clean
distclean:
	./build.sh distclean
