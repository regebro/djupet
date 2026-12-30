.PHONY: all copy_bac

all:
	python3 ./strip_comments.py djupet.bas > ../abc80sim/abcdir/djupet.bas

copy_bac:
	cp ../abc80sim/abcdir/djupet.bac .
	
