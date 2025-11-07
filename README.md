# ASR3 – Disponibilidad (Monolito replicado en AWS + ALB + RDS + JMeter)

Este repo contiene **Terraform** para levantar un **monolito Django** replicado en **3 instancias EC2** detrás de un **Application Load Balancer (ALB)**, con **PostgreSQL (RDS)** y **CloudWatch**. Incluye un plan de **JMeter** y un script para **calcular disponibilidad** (a partir del `.jtl`).

## Pasos rápidos
1) **Infra**: `cd infra/terraform && terraform init && terraform apply` (edita `terraform.tfvars.example`).
2) **Pruebas**: `jmeter -n -t load/jmeter/availability_test.jmx -JBASE_URL=http://<ALB_DNS> -l load/jmeter/results.jtl`
3) **Análisis**: `python scripts/calc_availability.py load/jmeter/results.jtl`

> Usa VPC/subnets por defecto. Si tu cuenta no las tiene, ajusta `vpc_id`/`public_subnet_ids`.
