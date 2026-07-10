# Compiler and flags
ASM = nasm
ASM_FLAGS = -f elf64
LD = ld

# Executable and object names
TARGET = index
SRC = index.asm
OBJ = index.o

# Default rule to build and run the program
all: $(TARGET)

# Rule to assemble the .asm file into an object file
$(OBJ): $(SRC)
	$(ASM) $(ASM_FLAGS) $(SRC) -o $(OBJ)

# Rule to link the object file into an executable
$(TARGET): $(OBJ)
	$(LD) $(OBJ) -o $(TARGET)

run: $(TARGET)
	./$(TARGET)

# Clean rule to remove generated files
clean:
	rm -f $(OBJ) $(TARGET)