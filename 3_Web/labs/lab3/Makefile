WILDFLY_HOME           ?= $(HOME)/wildfly-42.0.0.Final
WILDFLY_STANDALONE_DIR := $(WILDFLY_HOME)/standalone
DEPLOYMENTS_DIR        := $(WILDFLY_STANDALONE_DIR)/deployments

PROJECT_DIR  := .
WAR_NAME     := server.war
WAR_BUILD    := $(PROJECT_DIR)/target/$(WAR_NAME)
WAR_DEPLOYED := $(DEPLOYMENTS_DIR)/$(WAR_NAME)

HTTP_PORT    ?= 8080
MGMT_PORT    ?= 9990
BIND_ADDR    ?= 127.0.0.1
CONTEXT_PATH := /server

.PHONY: all build deploy undeploy run stop redeploy clean test logs

all: run

build:
	mvn -f $(PROJECT_DIR)/pom.xml clean package

deploy: build
	cp $(WAR_BUILD) $(WAR_DEPLOYED)
	@while [ ! -f $(WAR_DEPLOYED).deployed ] && [ ! -f $(WAR_DEPLOYED).failed ]; do sleep 1; done
	@if [ -f $(WAR_DEPLOYED).failed ]; then cat $(WAR_DEPLOYED).failed; exit 1; fi
	@echo "Deployed: http://localhost:$(HTTP_PORT)$(CONTEXT_PATH)/"

undeploy:
	-rm -rf $(WAR_DEPLOYED) $(WAR_DEPLOYED).deployed $(WAR_DEPLOYED).failed
	-rm -rf $(WILDFLY_HOME)/standalone/tmp/*
	@sleep 1

run:
	$(WILDFLY_HOME)/bin/standalone.sh \
		-b $(BIND_ADDR) \
		-Djboss.http.port=$(HTTP_PORT) \
		-Djboss.management.http.port=$(MGMT_PORT)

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