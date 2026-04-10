%% Network Traffic Anomaly Detection — Applying MATLAB Fundamentals
%  Prem Madishetty | MATLAB Onramp Concepts Applied to Cybersecurity
%
%  This script demonstrates how MATLAB array operations, logical indexing,
%  plotting, and data import concepts from MATLAB Onramp directly apply
%  to SOC-level network anomaly detection.
%
%  Concepts used:
%    - Vectors & Matrices (Ch 4)
%    - Array Calculations (Ch 6)
%    - Logical Arrays & Indexing (Ch 12)
%    - Plotting (Ch 9)
%    - Programming with conditionals & loops (Ch 13)

%% 1. Simulate Network Telemetry (24-hour window, 1-min intervals)
rng(42);  % Reproducibility
n_samples = 1440;  % 24h × 60min
time_hours = linspace(0, 24, n_samples);

% Baseline traffic pattern (sinusoidal — peaks during business hours)
baseline = 500 + 300 * sin(2*pi*(time_hours - 6)/24);
baseline = max(baseline, 100);  % Floor at 100 packets/min

% Normal noise
noise = 40 * randn(1, n_samples);

% Inject anomalies (simulated attack patterns)
anomaly_signal = zeros(1, n_samples);

% DDoS burst at 14:30-14:45 (indices ~870-885)
ddos_start = 870; ddos_end = 885;
anomaly_signal(ddos_start:ddos_end) = 1200 + 400*rand(1, ddos_end-ddos_start+1);

% Data exfiltration at 02:00-02:30 (low-volume but sustained)
exfil_start = 120; exfil_end = 150;
anomaly_signal(exfil_start:exfil_end) = 350;

% Port scan spike at 22:15 (single spike)
scan_idx = 1335;
anomaly_signal(scan_idx:scan_idx+3) = 900;

% Combined signal
traffic = baseline + noise + anomaly_signal;
traffic = max(traffic, 0);  % No negative traffic

%% 2. Statistical Baseline (Moving Average + Standard Deviation)
window = 30;  % 30-minute rolling window

% Moving average using array operations
moving_avg = movmean(traffic, window);
moving_std = movstd(traffic, window);

%% 3. Anomaly Detection via Logical Indexing
%  This is the core MATLAB Onramp concept: logical arrays for filtering
sigma_multiplier = 3;
upper_bound = moving_avg + sigma_multiplier * moving_std;
lower_bound = moving_avg - sigma_multiplier * moving_std;

% Logical array — true where traffic exceeds bounds
is_anomaly = (traffic > upper_bound) | (traffic < lower_bound);

% Extract anomalous data points using logical indexing
anomaly_times  = time_hours(is_anomaly);
anomaly_values = traffic(is_anomaly);

fprintf('=== Network Anomaly Detection Report ===\n\n');
fprintf('  Monitoring window:    24 hours (%d samples)\n', n_samples);
fprintf('  Detection threshold:  %dσ from rolling mean\n', sigma_multiplier);
fprintf('  Total anomalies:      %d data points flagged\n', sum(is_anomaly));
fprintf('  Anomaly rate:         %.2f%%\n\n', 100*sum(is_anomaly)/n_samples);

%% 4. Classify Anomaly Clusters
%  Group contiguous anomalous points into incidents
anomaly_indices = find(is_anomaly);
if ~isempty(anomaly_indices)
    gaps = diff(anomaly_indices);
    cluster_breaks = find(gaps > 5);  % 5-min gap = new incident
    
    cluster_starts = [anomaly_indices(1), anomaly_indices(cluster_breaks+1)];
    cluster_ends   = [anomaly_indices(cluster_breaks), anomaly_indices(end)];
    
    fprintf('  Incident Clusters Detected: %d\n\n', length(cluster_starts));
    
    severity_labels = {'LOW','MEDIUM','HIGH','CRITICAL'};
    for c = 1:length(cluster_starts)
        cluster_range = cluster_starts(c):cluster_ends(c);
        peak_val = max(traffic(cluster_range));
        deviation = (peak_val - moving_avg(cluster_starts(c))) / moving_std(cluster_starts(c));
        
        % Severity classification using conditionals (Ch 13)
        if deviation > 10
            severity = 4;
        elseif deviation > 6
            severity = 3;
        elseif deviation > 3
            severity = 2;
        else
            severity = 1;
        end
        
        fprintf('  Incident #%d\n', c);
        fprintf('    Time:      %05.2f — %05.2f hrs\n', time_hours(cluster_starts(c)), time_hours(cluster_ends(c)));
        fprintf('    Duration:  %d minutes\n', cluster_ends(c) - cluster_starts(c));
        fprintf('    Peak:      %.0f packets/min (%.1fσ deviation)\n', peak_val, deviation);
        fprintf('    Severity:  %s\n\n', severity_labels{severity});
    end
end

%% 5. Visualization — Traffic Timeline with Anomalies
figure('Color','w','Position',[100 100 900 500]);

% Main traffic plot
subplot(2,1,1);
hold on;
area(time_hours, upper_bound, 'FaceColor', [0.9 0.95 1.0], 'EdgeColor', 'none', 'FaceAlpha', 0.5);
area(time_hours, lower_bound, 'FaceColor', [1 1 1], 'EdgeColor', 'none');
plot(time_hours, traffic, 'Color', [0.3 0.3 0.3], 'LineWidth', 0.5);
plot(time_hours, moving_avg, 'b-', 'LineWidth', 1.5);
scatter(anomaly_times, anomaly_values, 20, 'r', 'filled');
hold off;

xlabel('Time (hours)');
ylabel('Packets/min');
title('Network Traffic Monitoring — 24-Hour Window');
legend('3σ Envelope', '', 'Raw Traffic', 'Baseline', 'Anomalies', 'Location', 'northwest');
xlim([0 24]);
grid on;

% Anomaly score subplot
subplot(2,1,2);
anomaly_score = abs(traffic - moving_avg) ./ moving_std;
anomaly_score(isnan(anomaly_score)) = 0;

bar(time_hours, anomaly_score, 1, 'FaceColor', [0.2 0.6 0.9], 'EdgeColor', 'none');
hold on;
yline(sigma_multiplier, '--r', sprintf('%dσ threshold', sigma_multiplier), 'LineWidth', 1.5);
hold off;

xlabel('Time (hours)');
ylabel('Z-Score');
title('Anomaly Score Over Time');
xlim([0 24]);
grid on;

fprintf('✓ Analysis complete. Review plots for visual confirmation.\n');
