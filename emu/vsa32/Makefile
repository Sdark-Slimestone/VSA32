# vsa32 ISA 模拟器
MAIN_SRC = src/main.c
EXECUTABLE = vsa32
TARGET_LIB = vsa32.a
SO_TARGET_LIB = $(TARGET_LIB:.a=.so)

OPTFLAGS ?=
CFLAGS = -g -O2 -Wall -Wextra -Isrc -I. -rdynamic -DNDEBUG -fPIC $(OPTFLAGS)
LIBS = -ldl $(OPTLIBS)
PREFIX ?= /usr/local

# NVBoard 可选接入（默认开启；没有 SDL/NVBoard 时用 make NVBOARD=0）
NVBOARD ?= 1
NVBOARD_HOME ?= /home/sdark/vsa32/nvboard
CXX ?= g++
NVBOARD_ARCHIVE = $(NVBOARD_HOME)/build/nvboard.a
NVBOARD_CXXFLAGS = -g -O2 -Wall -Wextra -I$(NVBOARD_HOME)/usr/include \
	-I$(NVBOARD_HOME)/include $(shell pkg-config --cflags sdl2 SDL2_image SDL2_ttf)
NVBOARD_LIBS = $(NVBOARD_ARCHIVE) $(shell pkg-config --libs sdl2 SDL2_image SDL2_ttf) \
	-lstdc++ -lm -lpthread
ifeq ($(NVBOARD),1)
  CFLAGS += -DVSA_NVBOARD=1
  NV_OBJ = build/vsa_nvboard.o
  NV_LINK = $(NVBOARD_LIBS)
else
  NV_OBJ =
  NV_LINK =
endif

ALL_SRCS = $(shell find src -name "*.c")
SOURCES = $(filter-out $(MAIN_SRC) src/main_simple.c, $(ALL_SRCS))
OBJECTS = $(patsubst src/%.c, build/%.o, $(SOURCES))

TARGET = build/$(TARGET_LIB)
SO_TARGET = build/$(SO_TARGET_LIB)

all: $(TARGET) $(SO_TARGET) $(EXECUTABLE)

SIMPLE_EXECUTABLE = vsa32-simple
.PHONY: simple
simple: $(SIMPLE_EXECUTABLE)
$(SIMPLE_EXECUTABLE): src/main_simple.c $(TARGET)
	$(CC) $(CFLAGS) $< -o $@ $(TARGET) $(LIBS)

dev: CFLAGS = -g -Wall -Isrc -Wall -Wextra $(OPTFLAGS)
dev: all

build:
	@mkdir -p build

build/%.o: src/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

build/vsa_nvboard.o: src/vsa_nvboard.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(NVBOARD_CXXFLAGS) -c $< -o $@

$(TARGET): build $(OBJECTS)
	ar rcs $@ $(OBJECTS)
	ranlib $@

$(SO_TARGET): $(TARGET) $(OBJECTS)
	$(CC) -shared -o $@ $(OBJECTS) $(LIBS)

$(EXECUTABLE): $(MAIN_SRC) $(TARGET) $(NV_OBJ)
	$(CC) $(CFLAGS) $< -o $(EXECUTABLE) $(TARGET) $(NV_OBJ) $(LIBS) $(NV_LINK)

# 构建 diff-test 动态库（给 NPC 的 diff 功能调用）
.PHONY: so
so: $(SO_TARGET)

clean:
	rm -rf build $(OBJECTS)
	rm -f $(EXECUTABLE)
