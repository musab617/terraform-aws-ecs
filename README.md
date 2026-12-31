# AWS infrastructure as code: ECS Fargate behind a load balancer

One `terraform apply` builds a network, a load balancer and a running container app on AWS. One `terraform destroy` removes all of it again.

I had already built most of this by hand in the AWS console and with the CLI ([network and load balancer labs](https://github.com/musab617/devops-hands-on-labs), [container app](https://github.com/musab617/docker-flask-redis)). Here I rebuilt it as code, 18 resources in total.

## Architecture

```mermaid
flowchart TB
    user((Internet)) -->|HTTP 80| alb[Application Load Balancer]
    subgraph vpc[VPC 10.1.0.0/16, two Availability Zones]
        alb -->|port 5000| task
        subgraph task[ECS task on Fargate]
            web[Flask + gunicorn] --> redis[Redis]
        end
    end
    ecr[Amazon ECR] -->|image| task
    task --> logs[CloudWatch Logs]
```

| File | What it builds |
|---|---|
| `network.tf` | VPC, internet gateway, public subnets in `eu-north-1a` and `eu-north-1b`, route table |
| `alb.tf` | Load balancer, listener, target group with health checks, security group |
| `ecs.tf` | Cluster, task definition, service, IAM role, log group, security group |
| `variables.tf` | Image tag and number of copies |

## Run it

You need Terraform, an AWS account, and an image called `flask-counter` in ECR ([how I built it](https://github.com/musab617/docker-flask-redis)).

```bash
aws login
terraform init
terraform plan
terraform apply
curl $(terraform output -raw app_url)/count
terraform destroy
```

![Terraform finished and the app answers through the load balancer](docs/apply-and-test.png)

## Security

- The containers only accept traffic from the load balancer's security group.
- The execution role can pull images and write logs, nothing else.
- There are no access keys or account numbers in the code. Terraform uses a temporary AWS login and looks up the image address in ECR.
- State files are kept out of Git, since they can contain secrets.

## Why code beats clicking

When I built the network by hand, one subnet ended up in the wrong Availability Zone because I missed a dropdown. In `network.tf` each subnet has its zone written next to it, and `terraform plan` shows it before anything is created.

## Limitations

- Redis runs inside the task, so the count starts over when the task is replaced, and running several copies would give each its own count. ElastiCache would solve both.
- The state file is local. For a team I would keep it in S3 with locking.
- Traffic is plain HTTP. A real domain would get a certificate and an HTTPS listener.
