PROJECT_ID ?= $(shell gcloud config get-value project)
IMAGE_A = gcr.io/$(PROJECT_ID)/service-a:latest
IMAGE_B = gcr.io/$(PROJECT_ID)/service-b:latest

.PHONY: build-a build-b build push deploy clean

build-a:
	docker build -t $(IMAGE_A) ./service-a

build-b:
	docker build -t $(IMAGE_B) ./service-b

push:
	docker push $(IMAGE_A)
	docker push $(IMAGE_B)

build-push: build-a build-b push

deploy:
	kubectl apply -f k8s/namespace.yaml
	kubectl apply -f k8s/

clean:
	rm -rf ./*pyc
