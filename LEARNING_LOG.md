# MATLAB Onramp — Learning Log

> Personal notes and reflections from each chapter. Written as a reference I can return to when I need to recall how specific MATLAB concepts work and how they connect to my security work.

---

## Chapter 1: Course Overview

Orientation to the browser-based MATLAB environment. No local install required — everything runs through MathWorks' cloud infrastructure. The course uses automated grading with immediate feedback on exercises.

---

## Chapter 2: Commands

MATLAB's Command Window functions like a powerful calculator with persistent state. Every expression evaluates immediately and the result is stored in `ans` unless you assign it to a named variable.

**Core pattern I keep coming back to:**
```matlab
x = 42;     % Semicolon = suppress output (clean workspace)
y = 42      % No semicolon = print result (useful for debugging)
```

**Security parallel:** This interactive REPL-style workflow is how I approach log analysis during incident triage. Run a query, inspect the output, refine the query. The semicolon discipline (knowing when to show vs. suppress output) matters when you're processing millions of log lines and only want to see anomalies.

---

## Chapter 3: MATLAB Desktop and Editor

Learned the four key workspace components: Command Window, Workspace Browser, Current Folder, and the Editor. The Editor is where scripts (`.m` files) live — reusable analysis workflows.

**Key takeaway:** Scripts turn ad-hoc analysis into repeatable procedures. In security operations, this is the difference between investigating an alert once and having a documented playbook that anyone on the SOC team can execute consistently.

**Debugging tools:** Breakpoints, step-through execution, and workspace variable inspection. These mirror how I debug SOAR playbooks in Palo Alto XSOAR — set a breakpoint at a decision node, inspect the data flowing through, and verify the logic.

---

## Chapter 4: Vectors and Matrices

This is where MATLAB stops being a calculator and becomes a data analysis engine. Everything is an array.

```matlab
row = [1 2 3 4 5];           % Spaces separate columns
col = [1; 2; 3; 4; 5];       % Semicolons separate rows
mat = [1 2 3; 4 5 6; 7 8 9]; % 3x3 matrix

% Generator functions I use constantly:
zeros(m, n)       % Pre-allocate
ones(m, n)        % Initialize to 1
rand(m, n)        % Random values [0,1]
linspace(a, b, n) % n evenly spaced points from a to b
```

**Mental model shift:** MATLAB is built around the idea that your data IS a matrix. A firewall log with 10,000 events and 8 fields is a 10,000×8 matrix. You don't iterate over rows — you operate on the entire structure at once.

---

## Chapter 5: Indexing into and Modifying Arrays

Indexing is the extraction mechanism — how you pull specific data from a larger dataset.

```matlab
A(2, 3)      % Row 2, Column 3
A(2, :)      % Entire row 2
A(:, 3)      % Entire column 3
A(1:3, 2:4)  % Submatrix: rows 1-3, cols 2-4
A(end, :)    % Last row (end keyword)
```

**The colon operator `:` is everywhere.** It's MATLAB's way of saying "all of them." `A(:, 3)` reads as "all rows, column 3." This mental model transfers directly to SQL (`SELECT col3 FROM table`) and to Splunk queries (`| table src_ip, dst_ip, bytes`).

**Security application:** When I pull CrowdStrike Falcon data into MATLAB for analysis, indexing lets me slice by any dimension — all events from a specific host, all events in a time window, all events matching a specific technique.

---

## Chapter 6: Array Calculations

The dot-operator convention is the most important syntax rule in MATLAB:

```matlab
a .* b   % Element-wise multiply
a ./ b   % Element-wise divide
a .^ 2   % Element-wise power

a * b    % Matrix multiplication (different!)
```

**Why this matters for security:** When I compute z-scores for 100,000 network sessions, element-wise operations process the entire dataset in one line. No loops. No iterator patterns. Just:

```matlab
z_scores = (bytes - mean(bytes)) ./ std(bytes);
```

This single line computes the anomaly score for every session simultaneously.

---

## Chapter 7: Calling Functions

MATLAB functions can return multiple values — a pattern unique to MATLAB that I find elegant:

```matlab
[max_val, max_idx] = max(data);
[sorted, order] = sort(data);
```

**Why the index matters:** In security, you often need both the anomalous value AND its position. "The highest z-score was 8.7" is less useful than "the highest z-score was 8.7, and it occurred at event #4,217 at 14:32 UTC from host 10.0.3.42."

---

## Chapter 8: Obtaining Help

`doc functionName` opens comprehensive documentation. MATLAB's docs are unusually well-written — they include the mathematical definition, syntax variants, and complete worked examples.

---

## Chapter 9: Plotting Data

Visualization is where raw numbers become situational awareness.

```matlab
plot(x, y, 'b-', 'LineWidth', 2);    % Blue solid line
hold on;                               % Overlay next plot
plot(x, y2, 'r--', 'LineWidth', 1.5);  % Red dashed line
hold off;
title('Network Traffic Over Time');
xlabel('Time (hours)');
ylabel('Packets/min');
legend('Inbound', 'Outbound');
grid on;
```

**The `hold on` / `hold off` pattern** is how you layer multiple data series onto one visualization. In security dashboards, this is how you overlay baseline traffic with anomaly markers, or plot multiple sensor feeds on the same timeline.

**Lesson learned:** Plotting isn't just the final step. It's often where you *discover* the story in the data. I've caught several false positive patterns in my network anomaly detection work that only became visible when plotted — statistical tests said "anomaly" but the visual clearly showed a predictable daily pattern.

---

## Chapter 10: Review Problems

Integrated exercises combining array creation, indexing, computation, and plotting. The problems are structured to force you to chain operations together — which is how real analysis works.

---

## Chapter 11: Importing Data

MATLAB's `readtable()` function imports CSVs and spreadsheets into table objects with named columns:

```matlab
T = readtable('firewall_log.csv');
T.Properties.VariableNames    % See column names
T.src_ip                      % Access by column name
```

**Security relevance:** Every SIEM export, every threat intelligence feed, every compliance report starts as a CSV or structured data file. The Import Tool provides a visual preview that catches encoding issues, delimiter problems, and header misalignment before they corrupt your analysis.

---

## Chapter 12: Logical Arrays

**This is the most important chapter for my security work.**

Relational operators create logical arrays (true/false masks):

```matlab
data = [23 45 12 67 34 89 5 56];
mask = data > 30;    % [0 1 0 1 1 1 0 1]
```

Then logical indexing extracts matching elements without any loop:

```matlab
big_values = data(mask);           % [45 67 34 89 56]
big_values = data(data > 30);     % Same thing, one line
```

**Compound conditions** let you express complex filtering logic:

```matlab
% All events with high bytes AND unusual duration AND from external IPs
suspicious = events(events.bytes > threshold & ...
                    events.duration > 300 & ...
                    events.src_zone == "external", :);
```

**This is exactly how SIEM queries work.** The syntax is different, but the logic is identical to a Splunk query like `index=firewall bytes>10000 duration>300 src_zone="external"`. Understanding logical indexing at the array level gave me a deeper intuition for how detection rules actually filter data under the hood.

---

## Chapter 13: Programming

Conditional statements and loops:

```matlab
if severity > 8
    action = 'ESCALATE';
elseif severity > 5
    action = 'INVESTIGATE';
else
    action = 'LOG';
end
```

**Key insight from this chapter:** While MATLAB supports `for` and `while` loops, the language *discourages* them. If you're writing a loop, there's almost always a vectorized alternative that's faster and more readable. This mindset — "express the computation, don't spell out the iteration" — has made me a better programmer in every language.

---

## Chapter 14: Final Project — Stellar Motion

The capstone project ties everything together. The workflow:

1. Import stellar spectral data
2. Identify the H-alpha absorption line in each star's spectrum
3. Compute the wavelength shift (Δλ) from the expected rest position
4. Calculate radial velocity using `v = c × Δλ / λ_rest`
5. Classify each star as approaching (blueshift) or receding (redshift)
6. Visualize all spectra with the rest wavelength marked

**The breakthrough insight:** This workflow — **Baseline → Deviation → Score → Classify → Visualize** — is the exact same pattern used in every anomaly detection system I've worked with:

| Stellar Motion | Network Anomaly Detection |
|---|---|
| H-alpha rest wavelength (λ_rest) | Baseline traffic pattern (μ) |
| Observed wavelength (λ_obs) | Current traffic measurement (x) |
| Wavelength shift (Δλ) | Deviation from baseline (x - μ) |
| Radial velocity (v) | Anomaly score (z-score) |
| Approaching / Receding | Malicious / Benign |

I've implemented both versions in the [`code/`](code/) directory to make this parallel concrete.

---

## Chapter 15: Conclusion

Summary and recommended next courses. I went directly to Machine Learning Onramp and Deep Learning Onramp.

---

## What I'd Review First

If I come back to this material after a break:

1. **Logical indexing** (Ch 12) — The syntax fades fast but the concept is foundational
2. **Dot-operator convention** (Ch 6) — Forgetting the dot is the #1 MATLAB bug
3. **Plotting** (Ch 9) — The customization options go much deeper than this course covers
4. **`readtable()` options** (Ch 11) — Delimiter handling, date parsing, and encoding settings
