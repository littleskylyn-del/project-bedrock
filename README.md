# Project Bedrock

Orelaja Oluwaseyi Temidayo · altsoebar0260117

## Architecture

![Project Bedrock network, deployment and AWS services](architecture.png)

Online Boutique v0.10.7 runs on the EKS 1.37 cluster `project-bedrock-cluster` in `us-east-1`. The internet-facing ALB forwards HTTP traffic to the frontend pods. The managed node group uses three t3.medium workers across two private subnets. A single NAT gateway provides outbound connectivity. The cart service uses one ElastiCache Redis node, with TCP 6379 restricted to the VPC. Terraform stores the connection string in Secrets Manager. Prometheus collects cluster metrics and Grafana displays them in the monitoring namespace.

## Prerequisites

Use Git, Docker with Buildx, AWS CLI v2, Terraform 1.11 or later, kubectl, Helm 3 and jq. Work from the repository root. Use an AWS identity authorized to provision the stack. Set the region to us-east-1 and supply the alert address through TF_VAR_budget_email. The versioned S3 state bucket is bedrock-tfstate-altsoebar0260117 with Block Public Access enabled. The S3 backend uses native state locking. The repository secret BUDGET_EMAIL supplies the budget address to GitHub Actions.

## Rehearsal on the AWS Emulator

Build the emulator image from emulator/Dockerfile. Run it on local port 9297 with the emulator credential directory mounted, then configure the AWS CLI with the generated credentials and CA. Confirm that STS returns account 000000000000. In terraform/, create the Git-ignored emulator_override.tf with a local backend pointing to emulator.tfstate. Use a separate Terraform data directory.

```bash
cd terraform
export TF_DATA_DIR=.terraform-emulator
terraform init
terraform apply -var-file=emulator.tfvars -no-color | tee ../evidence/emulator-apply.txt
terraform plan -var-file=emulator.tfvars -no-color | tee ../evidence/emulator-replan.txt
```

The rehearsal created 69 resources. The second plan reported no changes. Remove the Redis hostname from the logs before committing them. Keep the local state, override and emulator credentials out of Git.

## Deploy

Use a fresh terminal with the real AWS profile and move the local backend override out of the Terraform module. Initialize the S3 backend without migrating emulator state. Review the plan before applying. The first real deployment created 70 resources, including the budget.

```bash
terraform -chdir=terraform init -reconfigure
terraform -chdir=terraform plan
terraform -chdir=terraform apply
aws eks update-kubeconfig --name project-bedrock-cluster --region us-east-1
kubectl get nodes
```

Install the AWS Load Balancer Controller using the chart release matching the IAM policy in terraform/iam_policy.json. The controller service account uses EKS Pod Identity.

```bash
helm repo add eks https://aws.github.io/eks-charts --force-update
helm repo update eks
helm upgrade --install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system --version 3.6.3 --set clusterName=project-bedrock-cluster \
  --set region=us-east-1 --set vpcId="$(terraform -chdir=terraform output -raw vpc_id)" \
  --set serviceAccount.create=true --set serviceAccount.name=aws-load-balancer-controller --wait
```

Run deploy.yml on main to publish the images, install release onlineboutique in online-boutique and apply k8s/ingress.yaml. The workflow reads the Redis address from Secrets Manager. Check all eleven pods, request /_healthz at the store URL in submission.json and place a demo order.

```bash
helm upgrade --install kps oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack \
  -n monitoring --create-namespace -f monitoring/kps-values.yaml --wait --timeout 15m
kubectl get pods -n monitoring
kubectl port-forward -n monitoring svc/kps-grafana 3000:80
```

Grafana evidence is in evidence/grafana-boutique.png. The bedrock-dev-view user can list pods across namespaces and describe secret metadata. The access checks deny Kubernetes secret reads, pod deletion, deployment creation and retrieval of the Redis secret value.

## Pipeline

GitHub Actions assumes bedrock-github-actions through OIDC. The role trust includes the immutable IDs for this repository. Terraform changes open a pull-request check that formats, validates and plans the infrastructure, then posts a comment headed “Terraform plan”. Merging to main triggers an apply gated by the production environment reviewer.

The deployment workflow runs for changes to src/, helm/ or k8s/ on main and supports manual dispatch. Its matrix builds eleven linux/amd64 images and tags each with the triggering commit SHA. The deploy job runs Helm after all builds succeed, applies the Ingress and requires HTTP 200 from the public health endpoint.

## Teardown

Keep the deployment available throughout the announced grading window. Outside that window, follow the exam’s work-session teardown instructions. At the repository root with the real deployer profile, perform the following steps in order.

1. Run `kubectl delete -f k8s/ingress.yaml`. Wait until the Application Load Balancer has disappeared from the EC2 console before continuing.
2. Run `helm uninstall kps -n monitoring`, then `helm uninstall onlineboutique -n online-boutique`, then `helm uninstall aws-load-balancer-controller -n kube-system`.
3. Review and run `terraform -chdir=terraform destroy`. A nonempty ECR repository or manually created IAM login credentials can block deletion. Inspect specific errors before removing any images or credentials needed for grading. Preserve the state bucket between sessions.
4. After the grade is published, deactivate and remove the grader access key if it remains. Once destruction is complete, empty the versioned state bucket, including object versions and delete markers, then delete the bucket.

After recreating the stack for grading, run the deployment workflow, restore monitoring, verify checkout, and refresh grading.json, the store URL and the grader’s access details before submission.
