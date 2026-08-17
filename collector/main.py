from fastapi import FastAPI 
import subprocess 
import json 
 
import time 
import docker 

app = FastAPI(
    title='Linux Metrics Collector', 
    description='Collects System Metrics using Bash Script'
)

 
# =========================
# Docker Client
# =========================
 

try:
    docker_client = docker.from_env()
except Exception:
    docker_client = None

def get_docker_metrics():

    if docker_client is None:
        return {
            "available": False
        }

    try:
        containers = docker_client.containers.list(all=True)

        running = len([
            c for c in containers
            if c.status == "running"
        ])

        images = docker_client.images.list()
        networks = docker_client.networks.list()
        volumes = docker_client.volumes.list()

        return {
            "containers": {
                "running": running,
                "total": len(containers)
            },
            "images": len(images),
            "networks": len(networks),
            "volumes": len(volumes),
            "available": True
        }

    except Exception as error:

        print("Docker error:", error)

        return {
            "available": False
        }
        
        
# =========================
# Metrics API
# =========================

@app.get('/status') 
def status(): 
    return {
        'status' : 'OK', 
        'service': 'metrics-collector'
    }
    
@app.get('/metrics')
def metrics(): 
    result = subprocess.run(
        ["bash", "metrics.sh"], capture_output=True, text=True
    )
    
    if result.returncode != 0: 
        return {
            'status': 'error',
            'message': result.stderr
        }
    
    data = json.loads(result.stdout)

    data["docker"] = get_docker_metrics()

    return data
    
    