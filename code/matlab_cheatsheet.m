%% MATLAB Onramp — Quick Reference Cheatsheet
%  Prem Madishetty | Completed April 8, 2020
%  Organized by chapter for fast recall

%% ══════════════════════════════════════════════════
%  Ch 2-3 | COMMANDS & ENVIRONMENT
%  ══════════════════════════════════════════════════

% Suppress output with semicolon
x = 42;          % No output
y = 42           % Prints to console

% Save / Load workspace
save mydata.mat
load mydata.mat

% Clear workspace
clear           % Remove all variables
clc             % Clear command window

%% ══════════════════════════════════════════════════
%  Ch 4 | VECTORS & MATRICES
%  ══════════════════════════════════════════════════

row_vec = [1 2 3 4 5];                    % Row vector
col_vec = [1; 2; 3; 4; 5];               % Column vector
matrix  = [1 2 3; 4 5 6; 7 8 9];         % 3x3 matrix

% Generator functions
z = zeros(3,4);          % 3x4 matrix of zeros
o = ones(2,3);           % 2x3 matrix of ones
r = rand(5,5);           % 5x5 random [0,1]
v = linspace(0,10,100);  % 100 points from 0 to 10
s = 1:0.5:10;            % 1, 1.5, 2, ..., 10

% Size inspection
[rows, cols] = size(matrix);
len = length(row_vec);
n   = numel(matrix);

%% ══════════════════════════════════════════════════
%  Ch 5 | INDEXING & MODIFICATION
%  ══════════════════════════════════════════════════

A = magic(5);

val      = A(2,3);        % Single element (row 2, col 3)
row2     = A(2,:);         % Entire row 2
col3     = A(:,3);         % Entire column 3
submat   = A(1:3, 2:4);   % Rows 1-3, cols 2-4
last_row = A(end,:);       % Last row

% Modify elements
A(1,1) = 99;
A(:,end) = 0;             % Zero out last column

%% ══════════════════════════════════════════════════
%  Ch 6 | ARRAY CALCULATIONS
%  ══════════════════════════════════════════════════

a = [1 2 3];
b = [4 5 6];

% Element-wise operations (DOT OPERATORS)
c = a .* b;    % [4 10 18]
d = a ./ b;    % [0.25 0.40 0.50]
e = a .^ 2;   % [1 4 9]

% Matrix multiplication (no dot)
M1 = [1 2; 3 4];
M2 = [5 6; 7 8];
product = M1 * M2;   % True matrix multiply

% Common array functions
total = sum(a);
avg   = mean(a);
mx    = max(a);
[mx_val, mx_idx] = max(a);  % Value AND index

%% ══════════════════════════════════════════════════
%  Ch 7-8 | FUNCTIONS & DOCUMENTATION
%  ══════════════════════════════════════════════════

% Multiple outputs
[max_val, idx] = max([3 7 2 9 4]);
[sorted, order] = sort([5 1 3]);

% Get help
% doc sort       % Opens documentation browser
% help sort      % Quick help in console

%% ══════════════════════════════════════════════════
%  Ch 9 | PLOTTING
%  ══════════════════════════════════════════════════

x = linspace(0, 2*pi, 100);
y1 = sin(x);
y2 = cos(x);

figure;
plot(x, y1, 'b-', 'LineWidth', 2);
hold on;
plot(x, y2, 'r--', 'LineWidth', 2);
hold off;

title('Trigonometric Functions');
xlabel('x (radians)');
ylabel('Amplitude');
legend('sin(x)', 'cos(x)');
grid on;

%% ══════════════════════════════════════════════════
%  Ch 11 | DATA IMPORT
%  ══════════════════════════════════════════════════

% From CSV
% T = readtable('data.csv');
% T.Properties.VariableNames
% T.ColumnName       % Access column by name

% From MAT file
% load('dataset.mat')

%% ══════════════════════════════════════════════════
%  Ch 12 | LOGICAL ARRAYS & INDEXING
%  ══════════════════════════════════════════════════

data = [23 45 12 67 34 89 5 56];

% Relational operators create logical arrays
mask = data > 30;          % [0 1 0 1 1 1 0 1]

% Logical indexing — extract matching elements
big_values = data(mask);   % [45 67 34 89 56]

% One-liner: filter directly
outliers = data(data > mean(data) + 2*std(data));

% Combine conditions
in_range = data(data > 20 & data < 60);  % [23 45 34 56]

%% ══════════════════════════════════════════════════
%  Ch 13 | PROGRAMMING
%  ══════════════════════════════════════════════════

% Conditionals
score = 85;
if score >= 90
    grade = 'A';
elseif score >= 80
    grade = 'B';
elseif score >= 70
    grade = 'C';
else
    grade = 'F';
end

% For loops
total = 0;
for i = 1:10
    total = total + i^2;
end

% While loops
n = 1;
while n < 1000
    n = n * 2;
end

% Vectorized alternative (PREFERRED over loops)
total_vec = sum((1:10).^2);  % Same result, faster
