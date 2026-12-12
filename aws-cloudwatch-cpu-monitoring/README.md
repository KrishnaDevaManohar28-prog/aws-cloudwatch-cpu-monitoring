# AWS CloudWatch CPU Monitoring & SNS Email Alerting

A hands-on AWS project that monitors an Amazon EC2 instance's CPU utilization with Amazon CloudWatch and sends email notifications through Amazon SNS when CPU usage reaches the configured threshold.

## Project objectives

- Launch an Amazon Linux 2023 EC2 instance.
- Create an Amazon SNS Standard topic and confirm an email subscription.
- Create a CloudWatch alarm for the instance's `CPUUtilization` metric.
- Generate a temporary CPU load with `stress-ng`.
- Verify the alarm notification and recovery email.
- Remove lab resources to avoid ongoing charges.

## Architecture

```text
Amazon EC2 (Amazon Linux 2023)
          |
          | CPUUtilization metric
          v
Amazon CloudWatch
          |
          | Threshold: >= 70%
          v
CloudWatch Alarm
          |
          | Alarm state notification
          v
Amazon SNS Standard Topic
          |
          v
Confirmed email subscription
```

## AWS services and tools

| Service/tool | Purpose |
|---|---|
| Amazon EC2 | Hosts the Linux test instance |
| Amazon CloudWatch | Collects and displays CPU metrics |
| CloudWatch Alarm | Detects CPU utilization at or above 70% |
| Amazon SNS | Delivers email notifications |
| Amazon Linux 2023 | EC2 operating system |
| `stress-ng` | Generates temporary CPU load |

## Configuration used

| Setting | Value |
|---|---|
| EC2 name | `CloudWatch-Lab-Server` |
| AMI | Amazon Linux 2023 |
| Instance type | `t3.micro` (or an available suitable type) |
| SNS topic | `CloudWatch-CPU-Alerts` |
| SNS protocol | Email |
| Metric | `CPUUtilization` |
| Statistic | Average |
| Alarm period | 1 minute with Detailed Monitoring; otherwise use a period compatible with Basic Monitoring |
| Threshold | Greater than or equal to 70% |
| Alarm name | `High-CPU-Alarm-Lab` |
| Stress duration | 180 seconds |

> **Monitoring note:** EC2 Basic Monitoring publishes metrics at 5-minute intervals. For a 1-minute CloudWatch period, enable EC2 Detailed Monitoring (additional charges may apply). If using Basic Monitoring, configure the alarm period appropriately, typically 5 minutes. Alarm evaluation and notification timing depend on the metric data and alarm settings.

## Implementation steps

### 1. Launch the EC2 instance

1. Open **EC2 → Instances → Launch instances**.
2. Name the instance `CloudWatch-Lab-Server`.
3. Select **Amazon Linux 2023**.
4. Choose `t3.micro` if available and suitable.
5. Select or create a key pair if SSH access is needed.
6. Use an appropriate VPC/subnet and security group. Restrict SSH access to your own IP; do not open SSH to the whole internet.
7. Launch the instance and wait for it to pass its status checks.
8. Record the instance ID.

### 2. Configure SNS email notifications

1. Open **Amazon SNS → Topics → Create topic**.
2. Create a Standard topic named `CloudWatch-CPU-Alerts`.
3. Open the topic and choose **Create subscription**.
4. Set Protocol to `Email` and enter an email address you can access.
5. Open the AWS subscription confirmation email and click **Confirm subscription**.
6. Verify that the subscription status is `Confirmed`.

### 3. Create the CloudWatch alarm

1. Open **CloudWatch → Alarms → Create alarm**.
2. Select **EC2 → Per-Instance Metrics**.
3. Find the EC2 instance and select `CPUUtilization`.
4. Configure:
   - Statistic: `Average`
   - Period: `1 minute` only when Detailed Monitoring is enabled; otherwise use a compatible period such as 5 minutes.
   - Threshold type: `Static`
   - Condition: `Greater/Equal`
   - Threshold: `70`
5. Configure an SNS notification for the `In alarm` state and select `CloudWatch-CPU-Alerts`.
6. Name the alarm `High-CPU-Alarm-Lab`.
7. Create the alarm and allow metric data to arrive.

### 4. Install stress-ng

Connect using EC2 Instance Connect or SSH, then run:

```bash
sudo dnf install -y stress-ng
stress-ng --version
```

If the package cannot be found in the configured repositories, investigate package availability for the selected Amazon Linux image before continuing.

### 5. Generate CPU load

Run the included script:

```bash
chmod +x commands/cpu-stress-test.sh
./commands/cpu-stress-test.sh
```

Or run the command directly:

```bash
stress-ng --cpu "$(nproc)" --timeout 180s &
```

Check CPU activity with:

```bash
top
```

Press `q` to exit `top`.

### 6. Verify the alarm and email

1. Open **CloudWatch → Alarms**.
2. Inspect `High-CPU-Alarm-Lab` and its metric graph.
3. Confirm that the alarm enters `In alarm` when enough datapoints meet the configured threshold.
4. Check the subscribed email inbox for the alarm notification.
5. After the stress test ends, allow enough metric datapoints to arrive and verify that the alarm returns to `OK`.
6. If configured, check for the recovery notification.

**Important:** A 180-second stress test does not guarantee an alarm transition with every evaluation configuration. If the alarm does not trigger, inspect the metric graph, alarm history, period, evaluation periods, and datapoints to alarm.

### 7. Clean up

After collecting evidence:

1. Terminate the lab EC2 instance.
2. Delete the CloudWatch alarm.
3. Delete the SNS topic.
4. Review the account for any other resources created for the lab.

Check the AWS Billing console for charges. Detailed Monitoring and other resources may incur costs.

## Screenshots

Add your own screenshots to the `screenshots/` folder. Suggested filenames:

1. `01-ec2-instance.png` — EC2 instance running and status checks passed.
2. `02-sns-topic.png` — SNS topic details.
3. `03-email-confirmation.png` — SNS subscription confirmed (hide your email address).
4. `04-cloudwatch-alarm.png` — Alarm configuration or alarm details.
5. `05-stress-ng-test.png` — Terminal showing the stress test and CPU activity.
6. `06-alarm-triggered.png` — CloudWatch alarm in `In alarm` state.
7. `07-email-alert.png` — SNS alarm email (hide personal information).
8. `08-alarm-recovered.png` — Alarm returned to `OK`.

Only include screenshots that you actually captured. Do not upload private keys, AWS access keys, account IDs if you prefer to keep them private, personal email addresses, or other credentials.

## Repository structure

```text
aws-cloudwatch-cpu-monitoring/
├── commands/
│   └── cpu-stress-test.sh
├── screenshots/
│   └── README.md
├── .gitignore
├── LICENSE
└── README.md
```

## Skills demonstrated

- AWS EC2 provisioning and Linux administration
- CloudWatch metrics and alarm configuration
- SNS topic and email subscription configuration
- CPU load testing and monitoring
- Troubleshooting alarm state transitions
- AWS resource cleanup

## Author

Add your name and GitHub profile here.
