# 🚀 Field Notes – AWS Serverless Notebook Application

A cloud-based notebook application built using AWS Serverless Services and Terraform. Users can create, view, and store notes through a simple web interface without managing traditional servers.

## 📌 Project Overview

**Field Notes** is a serverless web application developed to understand and implement AWS cloud services using Infrastructure as Code (IaC).

The application uses Amazon S3 to host the frontend, Amazon API Gateway to handle HTTP requests, AWS Lambda to process application logic, and Amazon DynamoDB to store notes.

Terraform is used to provision and manage the AWS infrastructure.

## 🏗️ Architecture

<img width="1752" height="897" alt="AWS Serverless Notes Architecture" src="https://github.com/user-attachments/assets/020185ad-0db0-4064-90b7-25d6efbc06d7" />



### Application Workflow

1. The user opens the Field Notes website hosted on Amazon S3.
2. JavaScript sends HTTP requests to Amazon API Gateway.
3. API Gateway forwards requests to AWS Lambda.
4. Lambda processes the request using Python.
5. Lambda communicates with Amazon DynamoDB.
6. DynamoDB stores and retrieves notebook entries.
7. The response is returned to the frontend and displayed to the user.

## ☁️ AWS Services Used

| AWS Service | Purpose |
|---|---|
| Amazon S3 | Static website hosting |
| Amazon API Gateway | HTTP API and request handling |
| AWS Lambda | Serverless backend processing |
| Amazon DynamoDB | NoSQL database for storing notes |
| AWS IAM | Lambda execution role and permissions |
| Amazon CloudWatch | Lambda logging and monitoring |

## 🛠️ Technologies Used

- **Infrastructure as Code:** Terraform
- **Cloud Platform:** Amazon Web Services (AWS)
- **Backend:** Python 3.12
- **Frontend:** HTML, CSS, JavaScript
- **Database:** Amazon DynamoDB
- **API:** Amazon API Gateway HTTP API
- **Version Control:** Git and GitHub
- **CLI:** AWS CLI
- **Development Environment:** Visual Studio Code

## ✨ Application Features

- Create new notes.
- View all saved notes.
- Retrieve individual notes.
- Store notes permanently in DynamoDB.
- Refresh the application to load saved notes.
- Serverless backend without managing EC2 instances.
- AWS infrastructure provisioned using Terraform.

## 📂 Project Structure

```text
terraform-serverless-project/
│
├── environments/
│   ├── dev/
│      ├── versions.tf
│      ├── provider.tf
│      ├── variables.tf
│      ├── terraform.tfvars.example
│      ├── main.tf
│      ├── outputs.tf
│      ├── iam.tf
│      ├── lambda.tf
│      ├── api.tf
│      └── frontend.tf
│
│
├── lambda/
│   └── app.py
│
├── frontend/
│   ├── index.html
│   ├── style.css
│   └── app.js
│
├── .gitignore
└── README.md
```

*Note: The initial implementation is deployed from `environments/dev`. The modules and prod directories are reserved for future expansion.*

## ⚙️ Prerequisites

Before deploying the project, install:

1. AWS Account
2. AWS CLI
3. Terraform
4. Python
5. Visual Studio Code
6. Git

Configure AWS CLI credentials:

```bash
aws configure
```

Verify your AWS authentication:

```bash
aws sts get-caller-identity
```

## 🚀 Deployment Steps

### Step 1: Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/terraform-serverless-field-notes.git
```

Navigate into the project:

```bash
cd terraform-serverless-field-notes
```

### Step 2: Configure Terraform Variables

Navigate to:

```bash
cd environments/dev
```

Copy the example variables file:

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Update the values if required:

```hcl
project_name = "terraform-proj"
environment  = "dev"
aws_region   = "us-east-1"
```

### Step 3: Create the Lambda Deployment Package

Return to the project root:

```powershell
cd ../..
```

Create the deployment ZIP:

```powershell
Compress-Archive -Path .\lambda\app.py -DestinationPath .\lambda\deployment.zip -Force
```

The ZIP must contain `app.py` at its root.

### Step 4: Initialize Terraform

Navigate to the development environment:

```powershell
cd environments/dev
```

Initialize Terraform:

```bash
terraform init
```

### Step 5: Validate Terraform Configuration

```bash
terraform fmt
terraform validate
```

### Step 6: Review Infrastructure Changes

```bash
terraform plan
```

Review the resources Terraform plans to create before proceeding.

### Step 7: Deploy AWS Infrastructure

```bash
terraform apply
```

Review the deployment plan and type `yes` when prompted.

### Step 8: Retrieve Application URL

After successful deployment:

```bash
terraform output
```

Retrieve the frontend website URL:

```bash
terraform output -raw frontend_website_url
```

Open the generated URL in your browser.

## 🧪 Testing

The application was tested using AWS CLI, direct Lambda invocation, API Gateway requests, and the deployed frontend.

### API Endpoints

| HTTP Method | Endpoint | Description |
|---|---|---|
| POST | `/notes` | Create a new note |
| GET | `/notes` | Retrieve all notes |
| GET | `/notes/{note_id}` | Retrieve a specific note |

### Testing Workflow

1. Create a note through the website.
2. Verify that the API returns a successful response.
3. Check the stored note in DynamoDB.
4. Retrieve all notes through the API.
5. Retrieve an individual note using its ID.
6. Refresh the website and verify that saved notes remain available.

## 🔐 Security Considerations

- IAM permissions are configured to restrict Lambda access to the required DynamoDB operations.
- Lambda uses an IAM execution role instead of hardcoded AWS credentials.
- CloudWatch log retention is configured to 7 days.
- Terraform state and variable files containing local configuration are excluded from Git.
- The current demonstration uses public-read S3 static website hosting over HTTP.

**Production improvement:** Use a private S3 bucket with CloudFront Origin Access Control (OAC), HTTPS, and appropriate application authentication before deploying a production-facing application.

## 💰 Cost Considerations

This project uses serverless AWS services to avoid managing continuously running application servers.

Potential costs include:

- S3 storage and requests.
- API Gateway requests.
- Lambda invocations and execution duration.
- DynamoDB read/write requests and storage.
- CloudWatch log ingestion and storage.

Actual costs depend on usage, account eligibility, and AWS pricing. Monitor AWS Billing and Cost Management.

## 🧹 Cleanup – Delete AWS Resources

To avoid unnecessary AWS charges after testing, navigate to the development environment:

```bash
cd environments/dev
```

Run:

```bash
terraform destroy
```

Review the resources Terraform plans to delete and confirm with:

```text
yes
```

**Warning:** This removes the Terraform-managed application infrastructure and its associated data. Back up any notes you want to keep before destroying the resources.

## 📚 Key Learnings

Through this project, I gained practical experience in:

- Understanding AWS Serverless Architecture.
- Deploying Python applications using AWS Lambda.
- Creating HTTP APIs using Amazon API Gateway.
- Working with Amazon DynamoDB.
- Configuring IAM roles and permissions.
- Hosting static websites using Amazon S3.
- Automating AWS infrastructure using Terraform.
- Testing APIs and debugging application issues.
- Managing source code using Git and GitHub.

## 🔮 Future Improvements

- Implement reusable Terraform modules.
- Configure separate development and production environments.
- Move Terraform state to remote S3 backend with state locking.
- Integrate Amazon CloudFront with private S3 hosting.
- Add user authentication and authorization.
- Add update and delete note functionality.
- Implement automated CI/CD using Jenkins or GitHub Actions.

## 👨‍💻 Author

**Mukesh**

Computer Science Engineering Student | Cloud & DevOps Enthusiast

Interested in AWS, DevOps, Infrastructure as Code, and Cloud Automation.

---

⭐ If you find this project useful, feel free to explore the repository and share your feedback.
