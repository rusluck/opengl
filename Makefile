# ---- Windows (MinGW) build using cmd.exe ----
SHELL       := cmd.exe
.SHELLFLAGS := /c

CC := gcc

BIN_DIR := bin
OBJ_DIR := $(BIN_DIR)/obj
TARGET  := $(BIN_DIR)/a.exe

# ---- GLFW (Win32 backend, compiled from source) ----
GLFW_SRC_NAMES := context init input monitor platform vulkan window \
                  egl_context osmesa_context wgl_context
GLFW_SRCS := $(wildcard $(addprefix glfw/src/,$(addsuffix .c,$(GLFW_SRC_NAMES)))) \
             $(wildcard glfw/src/null_*.c) \
             $(wildcard glfw/src/win32_*.c)
GLFW_OBJS := $(patsubst glfw/src/%.c,$(OBJ_DIR)/glfw/%.o,$(GLFW_SRCS))

# ---- GLAD ----
GLAD_SRCS := $(wildcard glad/src/*.c)
GLAD_OBJS := $(patsubst glad/src/%.c,$(OBJ_DIR)/glad/%.o,$(GLAD_SRCS))

# ---- Application ----
APP_SRCS := $(wildcard src/*.c)
APP_OBJS := $(patsubst src/%.c,$(OBJ_DIR)/app/%.o,$(APP_SRCS))

OBJS := $(GLFW_OBJS) $(GLAD_OBJS) $(APP_OBJS)

# ---- Flags ----
INCLUDES    := -Iglfw/include -Iglad/include
GLFW_CFLAGS := -O2 -w -D_GLFW_WIN32 -DUNICODE -D_UNICODE $(INCLUDES)
GLAD_CFLAGS := -O2 -w $(INCLUDES)
APP_CFLAGS  := -std=c11 -Wall -Wextra -g $(INCLUDES) -MMD -MP
LDFLAGS     := -static
LDLIBS      := -lgdi32 -lopengl32

# Convert / to \ for cmd.exe
winpath = $(subst /,\,$(1))
mkdir_for = @if not exist "$(call winpath,$(@D))" mkdir "$(call winpath,$(@D))"

.PHONY: all run clean

all: $(TARGET)

$(TARGET): $(OBJS)
	$(call mkdir_for)
	$(CC) $(LDFLAGS) $^ -o $@ $(LDLIBS)

$(OBJ_DIR)/glfw/%.o: glfw/src/%.c
	$(call mkdir_for)
	$(CC) $(GLFW_CFLAGS) -c $< -o $@

$(OBJ_DIR)/glad/%.o: glad/src/%.c
	$(call mkdir_for)
	$(CC) $(GLAD_CFLAGS) -c $< -o $@

$(OBJ_DIR)/app/%.o: src/%.c
	$(call mkdir_for)
	$(CC) $(APP_CFLAGS) -c $< -o $@

run: $(TARGET)
	@cd $(BIN_DIR) && a.exe

clean:
	@if exist "$(BIN_DIR)" rmdir /s /q "$(BIN_DIR)"

-include $(APP_OBJS:.o=.d)
