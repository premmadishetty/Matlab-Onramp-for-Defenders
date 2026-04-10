%% Stellar Motion Analysis — Doppler Shift Detection
%  MATLAB Onramp Final Project | Prem Madishetty
%  Concept: Detect stellar radial velocity from spectral line shifts
%  Cybersecurity Parallel: Signal anomaly detection in network telemetry
%
%  The Doppler effect causes absorption lines to shift in a star's spectrum:
%    - Blueshift (toward us)  → shorter wavelength
%    - Redshift (away from us) → longer wavelength
%
%  Formula:  v = c * (lambda_observed - lambda_rest) / lambda_rest
%  where c = speed of light (3e5 km/s)

%% 1. Define Constants
c = 3e5;                          % Speed of light (km/s)
lambda_rest = 656.28;             % H-alpha rest wavelength (nm)

%% 2. Simulated Observed Wavelengths (7 stars)
%  These represent H-alpha line positions measured from stellar spectra
star_names = {'HD 9826','HD 190360','HD 117176','HD 4208','HD 136118','HD 33636','HD 23079'};
lambda_obs = [656.35, 656.21, 656.06, 656.42, 656.30, 655.97, 656.51];

%% 3. Compute Radial Velocities
delta_lambda = lambda_obs - lambda_rest;      % Wavelength shift
velocities  = c .* delta_lambda / lambda_rest; % Radial velocity (km/s)

%% 4. Classify Motion Direction
%  Positive velocity = receding (redshift)
%  Negative velocity = approaching (blueshift)
is_approaching = velocities < 0;
is_receding    = velocities > 0;

fprintf('\n=== Stellar Radial Velocity Analysis ===\n\n');
for i = 1:length(star_names)
    if is_approaching(i)
        direction = 'APPROACHING (blueshift)';
    else
        direction = 'RECEDING    (redshift)';
    end
    fprintf('  %-12s | λ_obs = %.2f nm | Δλ = %+.2f nm | v = %+8.2f km/s | %s\n', ...
        star_names{i}, lambda_obs(i), delta_lambda(i), velocities(i), direction);
end

%% 5. Visualization — Velocity Bar Chart
figure('Color','w','Position',[100 100 800 450]);

bar_colors = zeros(length(velocities), 3);
for i = 1:length(velocities)
    if velocities(i) < 0
        bar_colors(i,:) = [0.2, 0.5, 0.9];   % Blue for approaching
    else
        bar_colors(i,:) = [0.9, 0.3, 0.2];   % Red for receding
    end
end

b = bar(velocities);
b.FaceColor = 'flat';
b.CData = bar_colors;

set(gca, 'XTickLabel', star_names, 'XTickLabelRotation', 35);
xlabel('Star Identifier');
ylabel('Radial Velocity (km/s)');
title('Stellar Radial Velocities via Doppler Shift');
yline(0, '--k', 'LineWidth', 1);
grid on;

%% 6. Anomaly Detection Parallel
%  In cybersecurity, the same pattern-matching approach applies:
%    - "Rest wavelength"  →  Baseline network behavior
%    - "Observed shift"   →  Deviation in traffic patterns
%    - "Velocity calc"    →  Anomaly score
%
%  Stars with extreme velocities = network hosts with extreme deviations

threshold = 2 * std(velocities);  % 2-sigma threshold
anomalies = abs(velocities) > threshold;

fprintf('\n=== Anomaly Detection (2σ threshold = %.2f km/s) ===\n', threshold);
for i = 1:length(star_names)
    if anomalies(i)
        fprintf('  ⚠  %s flagged as anomalous (v = %+.2f km/s)\n', star_names{i}, velocities(i));
    end
end

%% 7. Spectral Comparison Plot
figure('Color','w','Position',[100 100 800 400]);

% Simulated absorption spectra (Gaussian dip at observed wavelength)
lambda_range = linspace(654, 659, 500);

hold on;
colors = lines(length(star_names));
for i = 1:length(star_names)
    spectrum = 1 - 0.6 * exp(-((lambda_range - lambda_obs(i)).^2) / 0.02);
    plot(lambda_range, spectrum + (i-1)*0.15, 'Color', colors(i,:), 'LineWidth', 1.5);
end
hold off;

xline(lambda_rest, '--r', 'H\alpha rest', 'LineWidth', 1.5, 'LabelOrientation','horizontal');
xlabel('Wavelength (nm)');
ylabel('Normalized Flux (stacked)');
title('Stellar Spectra — H\alpha Absorption Line Shifts');
legend(star_names, 'Location', 'eastoutside');
grid on;

fprintf('\n✓ Analysis complete. %d stars analyzed, %d anomalies detected.\n', ...
    length(star_names), sum(anomalies));
