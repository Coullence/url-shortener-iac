<!-- For Region -->
aws s3api create-bucket \
  --bucket collins-terraform-state-us-east-1 \
  --region us-east-1 \
  --create-bucket-configuration LocationConstraint=us-east-1

<!-- Infra -->
url-shortener-iac/
│
├── modules/
│   ├── vpc/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │
│   ├── eks/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │
│   ├── ecr/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│
├── envs/
│   ├── us-east-2/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── terraform.tfvars
│   │   ├── backend.tf
│
│   ├── ap-southeast-1/
│       ├── main.tf
│       ├── variables.tf
│       ├── terraform.tfvars
│       ├── backend.tf
│
├── global/   (optional for later)
│   ├── main.tf
│   ├── variables.tf
│   ├── backend.tf
│
└── .gitignore# url-shortener-iac
