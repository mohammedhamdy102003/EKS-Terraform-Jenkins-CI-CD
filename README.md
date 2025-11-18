# 🚀 Production-Ready EKS Cluster Deployment with Terraform and Jenkins CI/CD

Welcome to our Infrastructure as Code (IaC) project! This repository uses **Terraform** to define and manage a secure, scalable **Amazon EKS (Elastic Kubernetes Service)** cluster, with primary automation driven by **Jenkins**.

---

## 🌟 Project Overview

| Component | Description |
| :--- | :--- |
| **Primary Goal** | Automated provisioning of a production-ready EKS cluster, its dedicated VPC networking, and managed Node Groups. |
| **IaC Tool** | **Terraform** manages all AWS resources (VPC, EKS, IAM, etc.). |
| **Automation Focus** | **Jenkins** is the core CI/CD tool, handling the Terraform workflow (Init, Plan, Apply). |
| **Architecture** | Utilizes a modular approach to define public and private subnets, NAT Gateway, and dedicated IAM roles. |



---

## 🏗️ Repository Structure

The project adheres to best practices by separating the resource definition from the environment usage:

| Folder / File | Role |
| :--- | :--- |
| `Jenkinsfile` | **Jenkins Pipeline Definition:** This Groovy script defines the complete automation stages for Terraform (Init, Plan, Apply). **This is the core CI/CD file for your setup.** |
| `module/` | **EKS Module Blueprint:** Contains the reusable, foundational Terraform code (`main.tf`, `variables.tf`, etc.) that defines the EKS cluster and its networking. |
| `eks/` | **Environment Configuration:** Contains files that **call** the module in `module/`, passing environment-specific variables (e.g., cluster name, instance types). |
| `.github/workflows/` | **GitHub Actions (Alternative):** CI/CD definitions for users who prefer GitHub Actions. |
| `variables.tf` | Defines all required input variables for the Terraform configuration. |

---

## ⚙️ Prerequisites

To run this project, ensure you have the following configured:

1.  **Jenkins Server:** Must be set up with necessary plugins (e.g., Git Plugin, Pipeline) and configured Agents.
2.  **AWS Credentials:** IAM user credentials configured in **Jenkins Credential Manager**.
3.  **Terraform:** (v1.0.0 or later) installed on the Jenkins Agents.
4.  **kubectl:** For interacting with the EKS cluster after creation.

---

## 🚀 Jenkins Pipeline Setup

To deploy the infrastructure via Jenkins:

1.  **Create a New Job:** In the Jenkins UI, create a new **Pipeline Job**.
2.  **Configure SCM:** Point the job's Source Code Management (SCM) to this Git repository.
3.  **Define Pipeline:** Select "**Pipeline script from SCM**" and set the Script Path to `Jenkinsfile`.
4.  **AWS Credentials:** Ensure the Jenkins job is configured to use the AWS credentials defined in the Credentials Manager.
5.  **Build:** Run the job. The pipeline should execute the Terraform workflow, often including a **Manual Approval Stage** after `Plan` before running `Apply`.

---

## 🗑️ Resource Destruction (Cleanup)

To destroy all provisioned AWS resources and avoid unnecessary charges, run the `destroy` command manually or through a dedicated Jenkins job:

```bash
# Ensure you are inside the eks/ directory
terraform destroy -var-file="[path/to/your_variables.tfvars]"