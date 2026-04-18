
SRC = lab2.asm
TARGET = lab2
OBJ = lab2.o

all:
	nasm -f elf64 -g $(SRC) -o $(OBJ)
	ld $(OBJ) -o $(TARGET)
more:
	nasm -f elf64 -g -DMORE $(SRC) -o $(OBJ)
	ld $(OBJ) -o $(TARGET)

clean:
	rm -f $(OBJ) $(TARGET)

run:
	./$(TARGET)