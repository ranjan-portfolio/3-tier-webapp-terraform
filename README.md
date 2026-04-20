### How to run

This script requires following inputs to run
1. Configure S3 for backend
    1.1 Create a S3 bucket manually in eu-west-2, bucket name : altium-ranjan-123
    or run below command (Please ensue AWS CLI is installed and conifg file is setup to required region)
    aws s3 mb s3://altium-ranjan-123
2. A Route53 domain (This is required to generate a valid ACM certificate). 
3. A Hosted zone id (This is required to generate a valid ACM certificate ) 

To run the script

1. cd to the project root folder
2. cd environment/poc
3. alias tf='terraform' 
4. tf init 
5. tf validate
6. tf plan -out plan.out
7. tf apply --auto-approve

### POC discussion

The POC was written to control ingress and egress network access, A requirement for PCI DSS 1.3.1 & 1.3.2

I have used a combination of security group and NACL to address the problem identified

SG details:

Layer 1 (Internet <-> ALB)
1. ALB will only accept incoming request from known IP over port 443
2. Traffic from ALB will egress only from CDE app layer
Layer 2 (ALB <->ASG )
3. CDE app layer only to accept incoming traffic from ALB layer
4. Outbound traffic only from Database layer (Layer 3) is accepted
5. For installation purpose outbound traffic ("172.66.147.243/32", "104.20.23.154/32") from example.com has been opened from ASG
6. For daily operation outboound traffic ("63.176.8.218/32", "35.157.26.135/32") from secureweb.com has been opened from ASG
Layer 3( ASG<->Database) 
7. MySQL (CDE Data layer) accepts only incoming request from App layer

NACL Details

APP NACL

1. NACL is registered with all subnets of the poc environment
2. CDE Application app inbound allow rule from ALB
3. Allow ephermal port inbound rules for daily operations
4. Deny rule for every other traffic coming to CDE Application app
5. Allow outbound rule for daily operations
6. Deny rule for everything else

DB NACL
1. Allow rule to accept request from CDE App Layer on port 3306
2. Deny rule to block all other requests
3. This is assumed that DB EC2 will have necessary mysql binary pre-installed

SSL enablement

ACM is used to generate certificate. DNS validation is used to generate ACM certificate.
(Requires valid domain and hosted zone in AWS)




### 5-Day Audit Mitigation Strategy

If full terraform rollout cannot be done in 5 days

1. I will use WAF on ALB to restrict traffic
2. Keep SGs and NACL restricted to known IP list
3. Rather than establishing connection to internet for web and db layer,
   get the required artifacts downloaded in a secure zone, scanned and upload in CDE environment
   via private , encrypted and version controlled S3 which can be accessed using VPC endpoint
4. I will use secret manager to store sensitive information (eg: Mysql DB password)
5. Document the changes

