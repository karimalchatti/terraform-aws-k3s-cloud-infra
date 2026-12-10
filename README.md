# Terraform + Ansible + k3s Cloud Infrastructure (AWS eu-north-1)
<img width="1344" height="756" alt="image" src="https://github.com/user-attachments/assets/0d34f4f5-c6a3-49a5-9ffb-594de53fad0a" />

Automated, zero-click cloud provisioning pipeline that builds an isolated AWS network and EC2 compute stack with **Terraform**, dynamically generates an **Ansible** inventory, configures **k3s (Kubernetes)** over SSH, deploys a resource-capped containerized web workload, and tears everything down cleanly ($0.00 idle spend).

## Architecture

    +-------------------------------------------------------------------------+

    |                        MacBook Air (Control Workstation)                |
    |  1. terraform apply  ---> Provisions VPC, SG, EC2 + writes inventory.ini|
    |  2. ansible-playbook ---> Installs k3s + applies cloud-app.yaml         |
    |  3. terraform destroy --> Wipes all 8 AWS resources cleanly ($0.00)     |
    +------------------------------------+------------------------------------+
                                         | AWS API (IAM Least-Privilege) & SSH
                                         v
    +-------------------------------------------------------------------------+

    |                    AWS Region: eu-north-1 (Stockholm)                   |
    |  +-------------------------------------------------------------------+  |
    |  | Custom VPC: karim-k3s-cloud-vpc (10.20.0.0/16)                    |  |
    |  |  +-------------------------------------------------------------+  |  |
    |  |  | Public Subnet (10.20.1.0/24) + Internet Gateway + Route 0/0 |  |  |
    |  |  |  +-------------------------------------------------------+  |  |  |
    |  |  |  | Security Group (karim-k3s-cloud-sg)                   |  |  |  |
    |  |  |  | * TCP 22 (SSH)     -> Restricted to Admin /32 IP     |  |  |  |
    |  |  |  | * TCP 80 / 30080   -> Public HTTP / NodePort Ingress |  |  |  |
    |  |  |  |  +-------------------------------------------------+  |  |  |  |
    |  |  |  |  | Ubuntu 24.04 EC2 (t3.small, 16 GiB gp3 EBS)     |  |  |  |  |
    |  |  |  |  | * k3s Single-Node Cluster                      |  |  |  |  |
    |  |  |  |  | * Namespace: cloud-capstone                    |  |  |  |  |
    |  |  |  |  | * 2x nginx:alpine Replicas + ConfigMap HTML     |  |  |  |  |
    |  |  |  |  | * NodePort Service (:30080 -> :80)             |  |  |  |  |
    |  |  |  |  +-------------------------------------------------+  |  |  |  |
    |  |  |  +-------------------------------------------------------+  |  |  |
    |  |  +-------------------------------------------------------------+  |  |
    |  +-------------------------------------------------------------------+  |
    +-------------------------------------------------------------------------+

## Security & FinOps Guardrails
* **Zero Hardcoded Secrets or IPs:** `allowed_ssh_cidr` is injected dynamically at runtime; `.gitignore` blocks `*.tfstate` and generated `inventory.ini` from version control.
* **Least-Privilege Network Perimeter:** SSH (`TCP 22`) is locked strictly to the operator's `/32` public IPv4 address; zero NAT Gateways are provisioned to avoid idle hourly charges.
* **Ephemeral Lifecycle:** Full `terraform destroy` cleanup leaves zero orphaned EC2 instances or EBS volumes.

## Quickstart

    # 1. Provision AWS VPC, Security Group, EC2 & generate ansible/inventory.ini
    cd terraform
    MY_IP="$(curl -fsSL https://checkip.amazonaws.com)/32"
    terraform init
    terraform apply -auto-approve -var="allowed_ssh_cidr=${MY_IP}"

    # 2. Install k3s and deploy the 2-replica Kubernetes workload
    cd ../ansible
    ansible-playbook -i inventory.ini deploy_k3s.yml

    # 3. Verify live HTTP delivery over Kubernetes NodePort 30080
    curl -s http://$(terraform -chdir=../terraform output -raw k3s_node_public_ip):30080

    # 4. Tear down all 8 AWS resources cleanly
    cd ../terraform
    terraform destroy -auto-approve -var="allowed_ssh_cidr=${MY_IP}"

## Real Engineering Issue Debugged
* **Intel macOS (`x86_64`) Python `cryptography` Build Failure:** Installing `ansible-core` under Python 3.9 attempted to compile `cryptography` from Rust/OpenSSL source and failed on `openssl-sys`. Resolved cleanly by enforcing prebuilt binary wheels (`pip install --only-binary=:all: "cryptography<43" ansible-core`) inside an isolated virtual environment.

## Cloud Infrastructure Architecture
![AWS Stockholm k3s Architecture](images/architecture.png)
