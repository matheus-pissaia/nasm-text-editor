# Compiler and flags
ASM = nasm
ASM_FLAGS = -f elf64 -I.
LD = ld

# Executable and object names
TARGET = bin
SRC_DIR = src
OBJ_DIR = obj

SRCS = $(wildcard $(SRC_DIR)/*.asm)
OBJS = $(SRCS:$(SRC_DIR)/%.asm=$(OBJ_DIR)/%.o)

# Default rule to build and run the program
all: $(TARGET)

# Rule to link the object files into an executable
$(TARGET): $(OBJS)
	$(LD) $(OBJS) -o $(TARGET)

# Rule to assemble the .asm file into an object file
$(OBJ_DIR)/%.o: $(SRC_DIR)/%.asm
	mkdir -p $(OBJ_DIR)
	$(ASM) $(ASM_FLAGS) $< -o $@

run: $(TARGET)
	./$(TARGET)

# Clean rule to remove generated files
clean:
	rm -rf $(OBJ_DIR) $(TARGET)
