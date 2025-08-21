# Take Home Assignment - EKS Deployment with Terraform

This project contains the necessary Terraform code and Kubernetes manifests to deploy a publicly accessible `go-httpbin` application on an AWS EKS cluster. The infrastructure is defined using Terraform, and the application is deployed using standard Kubernetes manifests.

## Project Structure

```
.
├── kubernetes/
│   ├── deployment.yml      # Defines the go-httpbin pods
│   ├── ingress.yml         # Exposes the service via an AWS Application Load Balancer
│   └── service.yml         # Provides internal networking for the pods
└── terraform/
    ├── main.tf             # Main Terraform configuration and provider setup
    ├── variables.tf        # Input variables for customization
    ├── vpc.tf              # Defines the VPC and networking resources
    ├── eks.tf              # Defines the EKS cluster, node group, and add-ons
    └── outputs.tf          # Defines outputs, like the kubectl configuration command
```

## Architecture

The infrastructure is provisioned on AWS using Terraform and is composed of the following core components:

1.  **VPC (Virtual Private Cloud)**: A dedicated and isolated network environment is created using the `terraform-aws-modules/vpc/aws` module. It includes:
    *   **Public Subnets**: For internet-facing resources like the NAT Gateway and the Application Load Balancer (ALB).
    *   **Private Subnets**: For the EKS worker nodes to ensure they are not directly exposed to the internet, enhancing security.
    *   **NAT Gateway**: Allows worker nodes in the private subnets to initiate outbound traffic to the internet (e.g., for pulling container images) while remaining inaccessible from the outside.

2.  **EKS (Elastic Kubernetes Service)**: A managed Kubernetes service provided by AWS.
    *   **Control Plane**: Managed entirely by AWS.
    *   **Data Plane (Worker Nodes)**: An EKS Managed Node Group consisting of EC2 instances (`t3.medium`) runs within the private subnets. These nodes are responsible for running the application pods.

3.  **AWS Load Balancer Controller**: This controller is installed as a managed EKS add-on via Terraform. It watches for `Ingress` resources in the cluster and automatically provisions an AWS Application Load Balancer (ALB) to route external traffic to the correct services.

### Traffic Flow

- A user sends an HTTP request to the DNS name of the AWS ALB.
- The ALB, located in the public subnets, receives the request.
- Based on the Ingress rules, the ALB forwards the traffic to the `go-httpbin-service`.
- The service routes the traffic to one of the `go-httpbin` pods running on a worker node in a private subnet.

---

## Prerequisites

*   [Terraform](https://www.terraform.io/downloads.html) >= 1.0
*   [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate credentials.
*   [kubectl](https://kubernetes.io/docs/tasks/tools/install-kubectl/)

---

## Configuration

The main configuration options are available in `terraform/variables.tf`.

*   `aws_region`: The AWS region to deploy the resources in (default: `ap-southeast-3`).
*   `cluster_name`: The name for the EKS cluster (default: `srin-assignment-cluster`).
*   `vpc_cidr`: The CIDR block for the VPC (default: `10.0.0.0/16`).

---

## Deployment Steps

### 1. Provision the Infrastructure

Navigate to the `terraform` directory and run the following commands. This will create the VPC, the EKS cluster, and install the AWS Load Balancer Controller.

```bash
# Navigate to the Terraform project folder
cd terraform

# Initialize the Terraform workspace (downloads providers and modules)
terraform init

# (Optional) See what resources will be created
terraform plan

# Apply the configuration to create the AWS EKS cluster
terraform apply --auto-approve
```

### 2. Configure `kubectl`

Once the `terraform apply` command is complete,updates your local kubeconfig file to grant `kubectl` access to your new EKS cluster.

```bash
# This command updates your local kubeconfig file
aws eks update-kubeconfig --region <your-region> --name <your-cluster-name>

# Verify that kubectl can connect to the cluster
kubectl get nodes
```

You should see a list of nodes with a `Ready` status.

### 3. Deploy the Go-Httpbin Application

Now that the cluster is ready, deploy the application using the Kubernetes manifests.

```bash
# Navigate back to the project's root directory
cd ..

# Apply all manifests in the kubernetes directory
kubectl apply -f kubernetes
```

This will create the Deployment, Service, and Ingress resources in your cluster.

## Verification

To verify that the application is running and accessible from the internet, you first need to get the public address of the Application Load Balancer.

```bash
kubectl get ingress go-httpbin-ingress
```

Once you have the address, you can test the endpoint using `curl` or your web browser.

```bash
# Replace <your-alb-address> with the DNS name from the previous command
curl http://<your-alb-address>/get
```

You should receive a JSON response from the `go-httpbin` application, confirming that the entire setup is working correctly.

## Clean Up Resources

To avoid ongoing charges for the AWS resources, you must destroy the infrastructure when you are finished.

```bash
# Navigate back to the Terraform project folder
cd terraform

# Destroy all resources managed by Terraform
terraform destroy --auto-approve
```