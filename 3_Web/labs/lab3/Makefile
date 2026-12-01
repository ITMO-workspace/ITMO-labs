WILDFLY_HOME           ?= $(HOME)/wildfly-42.0.0.Final
WILDFLY_STANDALONE_DIR := $(WILDFLY_HOME)/standalone
DEPLOYMENTS_DIR        := $(WILDFLY_STANDALONE_DIR)/deployments

PROJECT_DIR  := .
WAR_NAME     := server.war
WAR_BUILD    := $(PROJECT_DIR)/target/$(WAR_NAME)
WAR_DEPLOYED := $(DEPLOYMENTS_DIR)/$(WAR_NAME)

HTTP_PORT      := 24211
MGMT_PORT      := 24212
CONTEXT_PATH   := /server
HELIOS_USER    := s501993
HELIOS_HOST    := helios.cs.ifmo.ru
HELIOS_SSH_PORT := 2222

.PHONY: all build deploy undeploy run stop redeploy clean test logs ssh-tunnel

all: run

build:
	mvn -f $(PROJECT_DIR)/pom.xml clean package

deploy: build
	cp $(WAR_BUILD) $(WAR_DEPLOYED)
	@while [ ! -f $(WAR_DEPLOYED).deployed ] && [ ! -f $(WAR_DEPLOYED).failed ]; do sleep 1; done
	@if [ -f $(WAR_DEPLOYED).failed ]; then cat $(WAR_DEPLOYED).failed; exit 1; fi
	@echo "Deployed: http://localhost:$(HTTP_PORT)$(CONTEXT_PATH)/"

undeploy:
	-rm -f $(WAR_DEPLOYED) $(WAR_DEPLOYED).deployed $(WAR_DEPLOYED).failed

run:
	$(WILDFLY_HOME)/bin/standalone.sh

stop:
	$(WILDFLY_HOME)/bin/jboss-cli.sh --connect \
		--controller=remote+http://localhost:$(MGMT_PORT) \
		command=:shutdown || true

redeploy: undeploy deploy

clean:
	mvn -f $(PROJECT_DIR)/pom.xml clean
	-rm -f $(WAR_DEPLOYED) $(WAR_DEPLOYED).deployed $(WAR_DEPLOYED).failed

test:
	curl -i -X POST "http://localhost:$(HTTP_PORT)$(CONTEXT_PATH)/controller" \
		--data "x=1&y=2&r=3"

logs:
	tail -f $(WILDFLY_STANDALONE_DIR)/log/server.log

ssh-tunnel:
	ssh -p $(HELIOS_SSH_PORT) -L $(HTTP_PORT):127.0.0.1:$(HTTP_PORT) \
		$(HELIOS_USER)@$(HELIOS_HOST)