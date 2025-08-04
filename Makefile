
# -------- CONFIG --------
APP_NAME := check_python
SRC := check_python.c
BIN := $(APP_NAME)
DOCKER_IMAGE := openwrt-builder
DOCKER_TAG := latest
CONTAINER_NAME := openwrt-build-container
CONFIG_FILE := .config
DOCKERFILE := Dockerfile

# -------- TARGETS --------

all: build

# Biên dịch app C ra file thực thi
build:
	@echo "Compiling $(SRC)..."
	gcc -Wall -O2 -o $(BIN) $(SRC)

# Xây Docker image từ Dockerfile
docker-build:
	@echo "Building Docker image $(DOCKER_IMAGE)..."
	docker build -t $(DOCKER_IMAGE):$(DOCKER_TAG) .

# Chạy container để kiểm tra kết quả build OpenWRT
docker-run:
	@echo "Running Docker container $(CONTAINER_NAME)..."
	docker run --rm -it --name $(CONTAINER_NAME) $(DOCKER_IMAGE):$(DOCKER_TAG)

# Dọn file thực thi + xóa image nếu cần
clean:
	rm -f $(BIN)
	docker image rm $(DOCKER_IMAGE):$(DOCKER_TAG) || true

# Xem lại image & container
docker-images:
	docker images

docker-ps:
	docker ps -a

.PHONY: all build docker-build docker-run clean docker-images docker-ps

