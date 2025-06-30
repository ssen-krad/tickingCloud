# TickingCloud

A production-ready cloud application template using Docker to build image, Azure Kubernetes Service for container deployment and management, Terraform to set up the Infrastrcuture in Azure and Azure DevOps for CI/CD automation.

---

## Table of Contents

- [Overview](#overview)
- [Project Structure](#project-structure)
- [Component Details](#component-details)
  - [app/](#app)
  - [manifests/](#manifests)
  - [terraform/](#terraform)
  - [pipeline/](#pipeline)
- [Prerequisites](#prerequisites)
- [Setup Instructions](#setup-instructions)
  - [1. Clone the Repository](#1-clone-the-repository)
  - [2. Configure Azure Credentials](#2-configure-azure-credentials)
  - [3. Prepare Terraform Variables](#3-prepare-terraform-variables)
  - [4. (Optional) Configure remote backend](#4-optional-configure-remote-backend)
  - [5. Initialize and Apply Terraform](#5-initialize-and-apply-terraform)
  - [6. Deploy the Application](#6-deploy-the-application)
- [Security & Secrets Management](#security--secrets-management)
- [Production Considerations](#production-considerations)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

---

## Overview

TickingCloud is a template for deploying cloud-native applications using infrastructure as code (Terraform), declarative manifests, and automated CI/CD pipelines.  
This repository is designed for public sharing and **does not include sensitive information** such as subscription IDs or secrets.

**This project is Azure-focused:**  
All Terraform and Kubernetes manifests are designed for deployment on Azure Kubernetes Service (AKS) and Azure Application Gateway.  
The `pipeline/` folder provides sample CI/CD automation on Azure DevOps, for building, testing, and deploying your application.

---

## Project Structure

```
.
├── app/
|   └──app files/                
│      ├── app.py         # Main application entrypoint
│      ├── requirements.txt # Python dependencies
|      ├──Dockerfile # Docker File   
├── manifests/          # Deployment manifests (Kubernetes YAMLs)
│   ├── deployment.yaml # Kubernetes Deployment spec
│   ├── service.yaml    # Kubernetes Service spec
│   └── ingress.yaml    # Ingress for Azure Application Gateway
├── terraform/          # Terraform modules and configuration
|   ├──modules/
|   |   └──aks module/  # AKS Module
│   ├── main.tf         # Main Terraform configuration
│   ├── variables.tf    # Input variables definition
│   ├── outputs.tf      # Output values
│   └── terraform-<env>.tfvars # Variables file (do not commit secrets)
├── pipeline/           # CI/CD pipeline definitions  
└── README.md
```

---

## Component Details

### app/

- **Purpose:** Contains the source code for your application, which is a Python web service (see `app.py`). This folder is the starting point for your cloud-native app.
- **How to use:**
  - Develop your application logic in `app.py` and add any supporting modules or files as needed.
  - List your Python dependencies in `requirements.txt`.
  - A `Dockerfile` is provided to containerize the app for consistent deployment. The Dockerfile ensures the app runs as a non-root user for security.
- **Building and running locally:**
  1. (Optional) Create a virtual environment and install dependencies:
     ```sh
     cd app
     python -m venv venv
     source venv/bin/activate  # On Windows: venv\Scripts\activate
     pip install -r requirements.txt
     python app.py
     ```
     The app will be available at `http://localhost:80` (or as configured in your code).
     Test with:
     ```sh
     curl http://localhost/
     ```
     You should see a JSON response with a timestamp and your IP.
  2. To build and run the app in Docker:
     ```sh
     cd app
     docker build -t tickingcloud-app:latest .
     docker run -p 8080:8080 tickingcloud-app:latest
     ```
     The app will be available at `http://localhost:8080`.
     Test with:
     ```sh
     curl http://localhost:8080/
     ```
- **Pushing to a registry:**
  
  Note: `utunbu/tickingcloud` has been used in this project. It's a public repository and you can pull the existing images with tag: 205. 
  - After building and testing, tag and push your image to your container registry:
    ```sh
    docker tag tickingcloud-app:latest <your-registry>/tickingcloud-app:latest
    docker push <your-registry>/tickingcloud-app:latest
    ```
  - Update your Kubernetes deployment manifest to use this image.
- **Best practices:**
  - Keep application secrets and configuration out of source code; use environment variables or secret managers.
  - Update the `Dockerfile` if your app structure or dependencies change.
  - Ensure the container image is pushed to your registry before deploying to Kubernetes (see Setup Instructions).


### manifests/

- **Purpose:** Contains declarative Kubernetes YAML files for deploying your application to AKS.
- **Files:**
  - `deployment.yaml`: Defines the app deployment, including image, resource requests/limits, and container port (8080).
  - `service.yaml`: Exposes the app on port 80 and forwards to the container's port 8080.
  - `ingress.yaml`: Configures external access via Azure Application Gateway Ingress Controller (AGIC).
- **How to use:**
  1. **Update `deployment.yaml`:**
     - Set the `image:` field to your pushed container image (e.g., `utunbu/tickingcloud:<tag>`).
     - Ensure `containerPort` matches your app's listening port (default: 8080).
  2. **Update `service.yaml`:**
     - No changes needed unless you want to change the service name or ports.
     - By default, exposes port 80 and forwards to container port 8080.
  3. **Update `ingress.yaml`:**
     - Ensure the backend service name and port match your service.
  4. **Apply manifests:**
     ```sh
     kubectl apply -f manifests/
     ```
  5. **Verify deployment:**
     ```sh
     kubectl get pods
     kubectl get services
     kubectl get ingress
     ```
- **Notes:**
  - The Ingress will route external traffic to your service via Azure Application Gateway.
  - If you change the container port in your Dockerfile or deployment, update `service.yaml` accordingly.
  - For troubleshooting, see the Troubleshooting section.

### terraform/

- **Purpose:** Contains all infrastructure-as-code for provisioning Azure resources.
- **Files:**
  - `main.tf`: Main configuration (creates AKS cluster, networking, Application Gateway, etc.).
  - `variables.tf`: Defines input variables (e.g., resource group, location, cluster name).
  - `outputs.tf`: Exposes outputs (e.g., kubeconfig, resource IDs, AGIC identity).
  - `terraform-<env>.tfvars`: Variable values to be passed to Tarraform.
  - `backend.tf`: Configures remote state backend (Azure Storage Account).
  - `provider.tf`: Specifies required providers and versions.
  - `backend-qa.conf` / `backend-prod.conf`: Config files to pass on the backend details. These are only required locally and not needed to be set up in ADO pipelines. (do not commit these files).
  - `modules/`: Contains reusable Terraform modules (e.g., AKS cluster module).
- **How to use:**
  1. **Prepare variables:**
     - Fill in your values in `terraform-<env>.tfvars` file.
     - See `variables.tf` for all required variables and descriptions.
  2. **(Optional) Configure remote backend:**
     - Edit or create `backend-qa.conf` or `backend-prod.conf` with your Azure Storage details.
     - Do **not** commit these files.
     - Initialize backend with:
       ```sh
       terraform init -backend-config=backend-qa.conf
       ```
  3. **Initialize and apply:**
     ```sh
     cd terraform
     terraform init
     terraform plan -var-file="terraform-<env>.tfvars"
     terraform apply -var-file="terraform-<env>.tfvars"
     ```
  4. **Outputs:**
     - After apply, Terraform will output important values (e.g., kubeconfig, AGIC identity object ID).
     - Use these outputs for configuring `kubectl`.
- **Notes:**
  - Do **not** commit backend config files, or any secrets.
  - The `modules/aks cluster` module is reusable and parameterized for different environments.
  - For troubleshooting, see the Troubleshooting section.

### pipeline/

- **Purpose:** Contains CI/CD pipeline definitions and scripts for automated build, test, deployment, and infrastructure management.
- **Structure:**
  - `app/app-deployment.yaml`: Azure DevOps pipeline for building, pushing, and deploying the application container to AKS.
  - `infra/infra_deployment.yaml`: Azure DevOps pipeline for provisioning infrastructure (AKS, networking, etc.) using Terraform.
  - `infra/infra_destroy.yaml`: Azure DevOps pipeline for destroying infrastructure using Terraform.
- **How to use:**
  1. **Set up your CI/CD platform (Azure DevOps):**
     - Import these YAML files as pipelines in your Azure DevOps project.
     - Create required Service Connections:
       - **Azure Resource Manager** (for Terraform and AKS access)
       - **Docker Registry** (for pushing images)
       - **Kubernetes Service Connection** (for deploying to AKS)
     - Store secrets (e.g., Azure credentials, registry passwords, SSH keys) securely in Azure DevOps Library or Pipeline secrets.
  
  2. **Specify the public ssh key:**  
    The pipelines expect an SSH public key file (`ssh-pub.pub`) to be available as a Secure File in Azure DevOps.  
  - Generate one if needed:  
    ```sh
    ssh-keygen -t rsa -b 4096 -f ssh-pub
    ```
  - Upload `ssh-pub.pub` to Azure DevOps:  
    Go to Pipelines > Library > Secure files > + Secure file, and upload your `ssh-pub.pub`.  
  - The pipeline will use this file for AKS node access.
  
  3. **Configure pipeline parameters:**
     - When running pipelines, select the appropriate environment (`qa` or `prod`) as prompted.
     
  4. **Pipeline workflow:**
     - **infra_deployment.yaml:**  
       - Installs Terraform, downloads SSH key, initializes backend, validates, plans, and applies infrastructure changes.
     - **infra_destroy.yaml:**  
       - Same as above, but destroys infrastructure instead of creating it.
     - **app-deployment.yaml:**  
       - Builds and pushes the Docker image, replaces the build ID in the manifest, and deploys the app to AKS using the KubernetesManifest task.
  5. **Typical pipeline steps:**
     - **Build and push app image:**  
       - Triggered on code changes or manually.
     - **Deploy infrastructure:**  
       - Run manually or on demand for environment setup.
     - **Destroy infrastructure:**  
       - Run manually when you want to tear down resources and avoid cloud costs.
- **Notes:**
  - Update pipeline YAMLs to match your environment, naming conventions, and service connection names.
  - Do **not** commit secrets or sensitive files.
  - For troubleshooting, check pipeline logs and ensure all service connections and secrets are configured.
  - See comments in each YAML file for further details on each step.

---

**Example: Running the app deployment pipeline**
1. Go to Azure DevOps Pipelines.
2. Select the pipeline using `pipeline/app/app-deployment.yaml`.
3. Choose the environment (`qa` or `prod`) when prompted.
4. Monitor the build and deployment stages for success.

---

**For more details, see the comments in each pipeline YAML file and refer to [Azure DevOps documentation](https://learn.microsoft.com/en-us/azure/devops/pipelines/?view=azure-devops).**

**Required Service Connections for Azure DevOps:**
- **Azure Resource Manager:**  
  Used for Terraform and AKS access.  
  - Go to Project Settings > Service connections > New service connection > Azure Resource Manager.
  - Use "Service principal (automatic)" or "Managed Identity" as appropriate.
- **Docker Registry:**  
  Used for pushing images to your container registry (e.g., Docker Hub, Azure Container Registry).
  - Go to Project Settings > Service connections > New service connection > Docker Registry.
- **Kubernetes Service Connection:**  
  Used for deploying manifests to AKS.
  - Go to Project Settings > Service connections > New service connection > Kubernetes.
  - Use the kubeconfig output from Terraform or Azure DevOps integration.

**Make sure the names of your service connections match those referenced in the pipeline YAML files (e.g., `aks-serv-con-qa`, `aks-serv-con-prod`).**

---

## Prerequisites

- [Git](https://git-scm.com/)
- [Terraform](https://www.terraform.io/downloads)
- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- Access to an Azure subscription with permissions to create resources
- Azure DevOps for CI/CD

---

## Setup Instructions

> **Note:** You must use your own Azure subscription and Docker Hub (or other registry) account. All resource names and identifiers in this README and example files are placeholders—replace them with your own values as appropriate.


### 1. Clone the Repository

```sh
git clone https://metalOrg@dev.azure.com/metalOrg/TickingCloud-Azure/_git/TickingCloud
cd TickingCloud
```

### 2. Configure Azure Credentials

Log in to Azure and set your subscription:

```sh
az login
az account set --subscription "<your-subscription-id>"
```

  
### 3. Prepare Terraform Variables

Fill in the required variables in `terraform/terraform-<env>.tfvars` file.

Example (`terraform/terraform-<env>.tfvars`):

```hcl
resource_group_name = "your-resource-group"
location           = "your-region"
aks_name           = "tickingcloud-aks"
app_gateway_name   = "tickingcloud-agic"
# Add other required variables as defined in variables.tf
```

**Note:**  
Refer to `terraform/variables.tf` for all required variables and descriptions.

### 4. **(Optional) Configure remote backend:**
  - Edit or create `backend-qa.conf` or `backend-prod.conf` with your Azure Storage details.
  - Do **not** commit these files.
  - Initialize backend with:
    ```sh
    terraform init -backend-config=backend-<env>.conf

### 5. Initialize and Apply Terraform

```sh
cd terraform
terraform init
terraform plan -var-file="terraform-<env>.tfvars"
terraform apply -var-file="terraform-<env>.tfvars"
```

- `terraform init`: Initializes the working directory and downloads providers.
- `terraform plan`: Shows what will be created/changed.
- `terraform apply`: Provisions the infrastructure (e.g., AKS cluster, networking, Application Gateway).

**After apply:**  
- Terraform will output the Kubernetes config file location or credentials.
- Use the output to configure `kubectl`:

```sh
az aks get-credentials --resource-group <resource_group_name> --name <aks_name>
# or use the kubeconfig output from Terraform
```

### 6. Deploy the Application

- Build and push your application container:

```sh
# Example for Docker
docker build -t <your-registry>/tickingcloud-app:latest ./app
docker push <your-registry>/tickingcloud-app:latest
```

- Update `manifests/deployment.yaml` to use your image.
- Apply manifests to your cluster:

```sh
kubectl apply -f manifests/
```

- Check deployment status:

```sh
kubectl get pods
kubectl get services
kubectl get ingress
```

---

## Security & Secrets Management

- **Never commit secrets or sensitive data** (e.g., subscription IDs, passwords, keys).
- Use secret managers (e.g., Azure Key Vault, Kubernetes Secrets).
- Add sensitive files (e.g., `backend.tf`) to `.gitignore`.
- Use environment variables or secret references in manifests.
- Store pipeline secrets (e.g., Azure credentials, registry passwords) in your CI/CD platform's secure storage.

---

## Production Considerations

- Enable logging and monitoring for all resources (e.g., Azure Monitor).
- Use managed identity or service principals for automation.
- Set up CI/CD pipelines for automated deployment (see `pipeline/`).
- Regularly review and update dependencies.
- Apply least-privilege principles for IAM roles and policies.
- Enable autoscaling and configure resource limits/requests in manifests.
- Use network policies and secure endpoints.

---

## Troubleshooting

- **AGIC pod CrashLoopBackOff or Ingress has no IP:**  
  Ensure the AGIC managed identity has `Contributor` access to the Application Gateway and `Reader` access to the resource group.  
  Check pod logs:
  ```sh
  kubectl logs -n kube-system -l app.kubernetes.io/component=ingress-application-gateway
  ```
- **Terraform errors about permissions or delegation:**  
  Double-check subnet delegations and role assignments in your Terraform code.
- **Kubernetes resources not created:**  
  Ensure you are using the correct kubeconfig and context.
- **Pipeline failures:**  
  Check that all required service connections and secrets are configured in your CI/CD platform.

---

## Contributing

Contributions are welcome! Please submit pull requests.

---

## License

This project is licensed under the [MIT License](LICENSE).

---

**Note:** Replace placeholders and customize as needed for your specific Azure environment and application requirements.  
For detailed examples, see the comments in each file and refer to official documentation for Azure and your chosen CI/CD.