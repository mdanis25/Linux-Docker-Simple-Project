1. What is the difference between a Docker image and a container? 
 - A docker image is like a template/blueprint/snapshot. A image contains everything such as application code, dependencies, libraries and configuration etc need to run a application.
    On the other hand, A container is a running version of that image/blueprint. 

2. What does 9090:80 mean? 
 - Host port 9090 is connected to the container port 80. when we open http://localhost:9090 then docker sends the request to port 80 inside the container, where nginx is running. 


3. Why do containers need a Docker network? 
 - A docker network allows container to communicate with each other. In my project dashboard service needs to communicate with the metric-collector service. i used the service name instead of using a fixed ip address, beacuse a container can restart at any time, so its IP address may change.

4. Why do we use Docker volumes?
 - We know that containers are ephemeral means that when container take restart or deleted all data will be gone. so we have to take store data in somewhere. A volume keeps the data safe evenif the container is removed or recreated or restart. 
    docker volume = permanent data storage 

5. What problem does Docker Compose solve? 
 - docker composehelps us manage multiple containers together. In this project, i have up-and-run two services dashboard and collector at a time. Instead of starting and configuring them one by one, we can define everything in compose.yaml.
 