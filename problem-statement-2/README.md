
# Problem Statement 2 – System and Application Health Monitoring

## Overview

This project is developed as part of the AccuKnox technical assessment. It contains two Bash-based monitoring scripts designed to monitor Linux system resources and web application availability.

## Selected Objectives

- Objective 1: System Health Monitoring Script
- Objective 4: Application Health Checker

## Technologies Used

- Bash Scripting
- Linux (Ubuntu / WSL2)
- curl
- Docker
- Kubernetes
- Minikube
- NGINX Ingress
- Git and GitHub

## Project Structure

```text
problem-statement-2/
├── system-health-monitor.sh
├── application-health-checker.sh
├── README.md
├── .gitignore
├── logs/
│   ├── system-health.log
│   └── application-health.log
└── screenshots/
    ├── system-health-normal.png
    ├── system-health-alerts.png
    ├── system-health-logs.png
    ├── application-google-up.png
    ├── application-wisecow-down.png
    ├── application-wisecow-up.png
    └── application-health-logs.png
```

The logs directory is automatically generated during execution and excluded from version control.

## Prerequisites

- Linux or WSL2 environment
- Bash
- curl
- Standard Linux utilities: free, df, ps, awk, tee and uptime

Docker and Minikube are only required for reproducing the local Wisecow application tests.

## Installation

Clone the repository:

```bash
git clone https://github.com/saurabh17-7/AccuKnox-Assessment.git
cd AccuKnox-Assessment/problem-statement-2
```

Provide execution permissions:

```bash
chmod +x system-health-monitor.sh
chmod +x application-health-checker.sh
```

# Objective 1 – System Health Monitor

## Description

The system health monitoring script collects Linux system metrics, compares them against configurable thresholds and generates alerts when resource usage exceeds the defined limits.

## Features

- CPU utilization using Linux kernel statistics from /proc/stat
- Memory utilization monitoring
- Root filesystem disk usage monitoring
- Total process count
- Running and runnable process count
- Top five CPU-consuming processes
- Top five memory-consuming processes
- Configurable threshold values
- Threshold-based console alerts
- Automatic log generation
- Overall system health summary

## Default Thresholds

| Metric | Threshold |
|--------|-----------|
| CPU Usage | 80% |
| Memory Usage | 80% |
| Disk Usage | 80% |
| Total Processes | 200 |

These thresholds can be adjusted according to system requirements.

## Execution

Run the system health monitoring script:

```bash
./system-health-monitor.sh
```

## Alert Testing

Temporarily lower the thresholds to simulate warning conditions without overloading the system:

```bash
MEMORY_THRESHOLD=5 DISK_THRESHOLD=0 PROCESS_THRESHOLD=1 ./system-health-monitor.sh
```

The script generates alerts when the collected metrics exceed their configured thresholds.

## Log Verification

```bash
cat logs/system-health.log
```

## System Health Monitoring Results

### Normal System Health

![Normal System Health](screenshots/system-health-normal.png)

### Threshold-Based Alerts

![System Health Alerts](screenshots/system-health-alerts.png)

### System Health Logs

![System Health Logs](screenshots/system-health-logs.png)

# Objective 4 – Application Health Checker

## Description

The application health checker determines whether a web application is accessible by sending HTTP or HTTPS requests and evaluating the response status code.

The script supports both public websites and locally deployed applications.

## Features

- Dynamic application URL input
- HTTP and HTTPS support
- HTTP status code monitoring
- Application UP and DOWN detection
- Response time measurement
- Connection timeout handling
- HTTP redirect handling
- Self-signed TLS certificate verification
- Optional hostname resolution
- Automatic log generation
- Exit codes for automation

## Health Status Logic

| Condition | Status |
|-----------|--------|
| HTTP 200–299 | UP |
| Final HTTP 300–599 | DOWN |
| Connection failure | DOWN |
| Request timeout | DOWN |
| TLS verification failure | DOWN |

HTTP redirects are followed before evaluating the final response.

A curl status value of 000 indicates that no HTTP response was received.

## Exit Codes

| Exit Code | Description |
|-----------|-------------|
| 0 | Application is UP |
| 1 | Application is DOWN |
| 2 | Invalid arguments or log directory setup failure |

## Usage

```bash
./application-health-checker.sh <URL> [CA_CERTIFICATE] [RESOLVE]
```

## Test 1 – Public Website

```bash
./application-health-checker.sh https://www.google.com
```

Observed result:

- HTTP Status Code: 200
- Application Status: UP
- Response Time: 0.400067 seconds

![Google UP](screenshots/application-google-up.png)

## Test 2 – Wisecow Application DOWN

The health checker was tested while the local Kubernetes application was unavailable.

```bash
./application-health-checker.sh \
https://wisecow.local:8443 \
../tls/tls.crt \
wisecow.local:8443:127.0.0.1
```

Observed result:

- HTTP Status Code: 000
- Application Status: DOWN
- Reason: Connection failure

![Wisecow DOWN](screenshots/application-wisecow-down.png)

## Test 3 – Wisecow Application UP

Start the existing Minikube cluster:

```bash
minikube start
```

Verify Kubernetes pods:

```bash
kubectl get pods
```

Enable HTTPS port forwarding:

```bash
kubectl port-forward -n ingress-nginx \
service/ingress-nginx-controller 8443:443
```

In a separate terminal, execute:

```bash
./application-health-checker.sh \
https://wisecow.local:8443 \
../tls/tls.crt \
wisecow.local:8443:127.0.0.1
```

The local TLS certificate must first be generated using the instructions in Problem Statement 1.

Observed result:

- HTTP Status Code: 200
- Application Status: UP

![Wisecow UP](screenshots/application-wisecow-up.png)

## Application Health Logs

```bash
cat logs/application-health.log
```

![Application Health Logs](screenshots/application-health-logs.png)

## Test Results

| Test Scenario | Expected Result | Observed Result |
|---------------|-----------------|-----------------|
| Normal system health | HEALTHY | Passed |
| Memory threshold exceeded | WARNING | Passed |
| Disk threshold exceeded | WARNING | Passed |
| Process threshold exceeded | WARNING | Passed |
| Public website available | UP | Passed |
| Wisecow unavailable | DOWN | Passed |
| Wisecow restarted | UP | Passed |
| Port forwarding stopped | DOWN | Passed |
| Automatic log generation | Logs generated | Passed |

## Optional Scheduled Monitoring

The scripts perform individual health checks on each execution. They can be scheduled using cron for periodic monitoring.

For example, to execute the system health monitor every five minutes, use:

```bash
crontab -e
```

Add the following entry after replacing the path with your actual installation path:

```text
*/5 * * * * /absolute/path/system-health-monitor.sh
```

## Limitations

- System metrics represent the Linux environment in which the script executes.
- Disk monitoring currently covers the root filesystem.
- Application health checks measure HTTP availability rather than complete application functionality.
- Continuous monitoring requires an external scheduler.
- The Wisecow HTTPS endpoint is hosted locally using Minikube and port forwarding.

## Conclusion

Both selected objectives were implemented using Bash scripting. The scripts successfully demonstrate resource monitoring, configurable alerts, application availability detection, HTTPS verification and automatic logging.

## Author

Saurabh Pawar

AccuKnox Technical Assessment
