# **************************************************************************** #
#                                   COLORS                                     #
# **************************************************************************** #
RESET   = \033[0m
RED     = \033[1;31m
GREEN   = \033[1;32m
YELLOW  = \033[1;33m
BLUE    = \033[1;34m
PURPLE  = \033[1;35m

# **************************************************************************** #
#                                   PROJECT                                    #
# **************************************************************************** #
NAME        = inception
COMPOSE     = docker compose
COMPOSE_FILE= srcs/docker-compose.yml
DATA_DIR    = /home/$(USER)/data

# **************************************************************************** #
#                                   RULES                                      #
# **************************************************************************** #

all: up

up:
	@echo "$(BLUE)[$(NAME)] Ensuring data directories exist...$(RESET)"
	@mkdir -p $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress
	@echo "$(PURPLE)[$(NAME)] Starting containers (no rebuild)...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) up -d
	@echo "$(GREEN)[$(NAME)] Stack is up $(RESET)"

build:
	@echo "$(PURPLE)[$(NAME)] Building images (no cache bust)...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) build
	@echo "$(GREEN)[$(NAME)] Build done $(RESET)"

rebuild:
	@echo "$(RED)[$(NAME)] Full rebuild (no cache)...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) build --no-cache
	@$(COMPOSE) -f $(COMPOSE_FILE) up -d
	@echo "$(GREEN)[$(NAME)] Rebuild complete $(RESET)"

down:
	@echo "$(YELLOW)[$(NAME)] Stopping containers...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) down
	@echo "$(GREEN)[$(NAME)] Containers stopped $(RESET)"

clean:
	@echo "$(RED)[$(NAME)] Removing containers + volumes...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) down -v
	@echo "$(GREEN)[$(NAME)] Volumes removed $(RESET)"

fclean:
	@echo "$(RED)[WARNING] This will REMOVE all Docker images, volumes, and networks.$(RESET)"
	@echo "$(RED)[WARNING] This action is IRREVERSIBLE.$(RESET)"
	@printf "Type 'y' to confirm, anything else to cancel: "; \
	read ans; \
	if [ "$$ans" = "y" ]; then \
		echo "$(PURPLE)[$(NAME)] Stopping containers...$(RESET)"; \
		docker compose -f srcs/docker-compose.yml down; \
		echo "$(PURPLE)[$(NAME)] Pruning Docker system...$(RESET)"; \
		docker system prune -af --volumes; \
		echo "$(GREEN)[$(NAME)] Full cleanup completed $(RESET)"; \
	else \
		echo "$(YELLOW)[$(NAME)] fclean aborted $(RESET)"; \
	fi

re: fclean rebuild

# **************************************************************************** #
#                                INSPECTION                                    #
# **************************************************************************** #

images:
	@echo "$(BLUE)[$(NAME)] Docker images$(RESET)"
	@docker images

volumes:
	@echo "$(BLUE)[$(NAME)] Docker volumes$(RESET)"
	@docker volume ls

networks:
	@echo "$(BLUE)[$(NAME)] Docker networks$(RESET)"
	@docker network ls

inspect:
	@echo "$(BLUE)[$(NAME)] Inspecting compose stack$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) ps

view: inspect images volumes networks

logs:
	@echo "$(BLUE)[$(NAME)] Container logs$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) logs --no-color

# **************************************************************************** #
#                              QUICK ACCESS                                    #
# **************************************************************************** #

nginx:
	@docker exec -it srcs-nginx-1 sh

wordpress:
	@docker exec -it srcs-wordpress-1 sh

mariadb:
	@docker exec -it srcs-mariadb-1 sh
