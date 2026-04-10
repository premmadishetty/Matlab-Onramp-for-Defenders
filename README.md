# MATLAB Onramp — Cybersecurity Foundations

<p align="center">
  <img src="assets/banner.svg" alt="MATLAB Onramp Banner" width="100%"/>
</p>

> **Building the data analysis muscle that powers threat detection, anomaly scoring, and security telemetry.**

**Prem Madishetty** · AI Security Researcher · [LinkedIn](https://www.linkedin.com/in/madishettyprem/) · [GitHub](https://github.com/premmadishetty) · [Portfolio](https://the-matrix-awakens.vercel.app/)

---

## About This Repo

This repository documents my completion of [MathWorks MATLAB Onramp](https://matlabacademy.mathworks.com/details/matlab-onramp/gettingstarted) — a foundational course in MATLAB programming — and demonstrates how those concepts apply directly to cybersecurity operations. Every chapter is mapped to a real security use case.

<table>
  <tr>
    <td><strong>Course</strong></td>
    <td>MATLAB Onramp (MathWorks Training Services)</td>
  </tr>
  <tr>
    <td><strong>Status</strong></td>
    <td>✅ 100% Complete — April 8, 2020</td>
  </tr>
  <tr>
    <td><strong>Release</strong></td>
    <td>R2019b</td>
  </tr>
  <tr>
    <td><strong>Certificate</strong></td>
    <td><a href="certificates/MATLAB_Onramp_Certificate.pdf">View Certificate (PDF)</a></td>
  </tr>
  <tr>
    <td><strong>Progress Report</strong></td>
    <td><a href="certificates/MATLAB_Onramp_Progress_Report.pdf">View Full Report (PDF)</a></td>
  </tr>
</table>

---

## Why MATLAB Matters for Cybersecurity

MATLAB isn't a typical SOC analyst tool — but the skills it teaches are everywhere in security:

| MATLAB Concept | Cybersecurity Application |
|---|---|
| Array operations & vectorization | Processing millions of log entries without loops |
| Logical indexing & filtering | Isolating suspicious events from telemetry data |
| Statistical functions (mean, std) | Baseline modeling for anomaly detection |
| Data import & table manipulation | Ingesting SIEM exports, CSV threat feeds |
| Plotting & visualization | Building dashboards for threat landscape analysis |
| Scripting & automation | Repeatable analysis workflows for incident response |

---

## Repository Structure

```
├── certificates/
│   ├── MATLAB_Onramp_Certificate.pdf      # MathWorks completion certificate
│   └── MATLAB_Onramp_Progress_Report.pdf  # Chapter-by-chapter progress
│
├── code/
│   ├── stellar_motion_analysis.m          # Final project: Doppler shift detection
│   ├── network_anomaly_detection.m        # Applied: Network traffic anomaly detection
│   └── matlab_cheatsheet.m               # Quick reference organized by chapter
│
├── assets/
│   └── banner.svg                         # Repository banner graphic
│
├── LEARNING_LOG.md                        # Detailed chapter-by-chapter notes
└── README.md                             # This file
```

---

## Course → Security Mapping

### Chapters 2–3: Commands & Environment → Incident Response Scripting

The MATLAB command window and editor are where analysis happens interactively — run a command, see the result, adjust. This mirrors how I work in SOC operations: triaging an alert means running queries iteratively, not writing perfect scripts from scratch.

**Key skill:** Writing `.m` scripts that save and reproduce analysis steps. In security, this is the difference between ad-hoc investigation and a documented, repeatable IR workflow.

### Chapter 4: Vectors & Matrices → Log Telemetry as Data Structures

Every row of SIEM data is a vector. Every table of events is a matrix. MATLAB's native matrix operations process millions of rows at once — no Python `for` loops, no pandas overhead.

```matlab
% 10,000 firewall events: [timestamp, src_ip, dst_ip, port, bytes, duration]
events = readtable('firewall_log.csv');
bytes_per_session = events.bytes;
mean_bytes = mean(bytes_per_session);    % Baseline in one operation
```

### Chapter 5: Indexing → Surgical Data Extraction

Indexing is how you slice through noise to find the signal. Colon notation (`:`) and the `end` keyword let you extract exactly the rows and columns you need.

```matlab
% Extract all events to port 443 in the last hour
recent_https = events(events.port == 443 & events.timestamp > cutoff, :);
```

### Chapter 6: Array Calculations → Bulk Threat Scoring

Element-wise operations score every event simultaneously. The dot-operator convention (`.* ./ .^`) is the key to vectorized analysis.

```matlab
% Compute anomaly z-scores for all sessions at once
z_scores = (bytes_per_session - mean_bytes) ./ std(bytes_per_session);
```

### Chapter 9: Plotting → Security Dashboards

MATLAB's plotting creates the visual layer that turns raw telemetry into situational awareness. The `hold on` / `hold off` pattern overlays multiple data series on one timeline.

### Chapter 12: Logical Arrays → Alert Filtering

This is the single most important MATLAB concept for security work. Logical indexing eliminates loops entirely — you describe *what* you want, not *how* to find it.

```matlab
% Flag sessions with anomalous byte counts AND unusual duration
suspicious = events(z_scores > 3 & events.duration > threshold, :);
```

### Chapter 14: Final Project — Stellar Motion → Signal Anomaly Detection

The Stellar Motion project applies every concept to a real dataset: import spectral data, compute Doppler shifts, classify stars as approaching or receding, and visualize results. I've [reimplemented this project](code/stellar_motion_analysis.m) and built a parallel [network anomaly detector](code/network_anomaly_detection.m) using the same workflow.

---

## Code Artifacts

### 1. [`stellar_motion_analysis.m`](code/stellar_motion_analysis.m)

The course capstone project — detecting stellar radial velocities from spectral line shifts. Demonstrates the full pipeline: constants → data → computation → classification → visualization → anomaly detection.

### 2. [`network_anomaly_detection.m`](code/network_anomaly_detection.m)

The cybersecurity parallel — detecting network traffic anomalies using the same mathematical framework. Simulates 24 hours of network telemetry with injected DDoS, data exfiltration, and port scan events, then uses rolling statistics and logical indexing to detect and classify them.

### 3. [`matlab_cheatsheet.m`](code/matlab_cheatsheet.m)

A complete quick-reference organized by course chapter. Designed for fast recall when I need to brush up on syntax.

---

## Key Takeaways

**Logical indexing replaces loops.** In both MATLAB and security operations, the ability to express "give me all events where X AND Y" as a single array operation is the difference between a 30-second analysis and a 30-minute one.

**Vectorized operations scale.** Processing one million firewall log entries with element-wise operations takes the same cognitive effort as processing ten. The syntax doesn't change with scale.

**Visualization is analysis.** The Stellar Motion project taught me that plotting isn't the last step — it's where you discover patterns that statistics miss. This is why SOC dashboards exist.

**Baseline → Deviation → Alert.** The Doppler shift formula (`v = c * Δλ / λ_rest`) is structurally identical to a z-score anomaly detector (`score = (x - μ) / σ`). Both measure how far an observation deviates from what's expected. This pattern appears in every detection system I've built.

---

## Related Repositories

| Repository | Focus |
|---|---|
| [Machine Learning for Defenders](https://github.com/premmadishetty/machine-learning-for-defenders) | Classification workflows applied to phishing detection and alert tuning |
| [DL for Defenders](https://github.com/premmadishetty/dl-for-defenders) | CNNs and transfer learning applied to visual malware classification |

---

## License

Educational and portfolio use. Course content © MathWorks. Code in this repository is original work by Prem Madishetty, demonstrating concepts taught in the course.
