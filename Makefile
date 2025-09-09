
CC = cc
CFLAGS = -O3 -march=native -pipe -Wall -Wextra `pkg-config --cflags libkres`
LIBS = `pkg-config --libs libkres`
SRC = src/main.c src/resolver.c
OBJ = $(SRC:.c=.o)
BIN = bin/astracat

.PHONY: all clean

all: $(BIN)

$(BIN): $(SRC)
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -o $@ $(SRC) $(LIBS)

clean:
	rm -f $(BIN) $(OBJ)
