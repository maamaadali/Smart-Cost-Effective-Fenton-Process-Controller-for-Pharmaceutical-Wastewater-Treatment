%% =========================================================================
%  Project: INDUSTRIAL FENTON CONTROLLER (Economic & Smart Version)
%  Description: Finds the MINIMUM chemical cost required to treat C0.
% =========================================================================

clc; clear; close all;

disp('==========================================================');
disp('   SMART WASTEWATER TREATMENT CONTROLLER (COST-OPTIMIZED)');
disp('   Status: System Ready.');
disp('==========================================================');

%% -------------------------------------------------------------------------
%  STEP 1: SENSOR INPUT
%  -------------------------------------------------------------------------
fprintf('\n   >>> INPUT REQUIRED:\n');
C0_input = input('   Enter Incoming Concentration (mg/L): ');
if isempty(C0_input), C0_input = 50; end 

Standard_Limit = 5;     % Discharge Limit (mg/L)
Max_Process_Time = 60;  % Maximum allowed time (minutes)

% Industrial Prices (Relative Cost Units)
Price_H2O2 = 1.5;       % Cost per mM of H2O2
Price_Fe = 0.8;         % Cost per mM of Fe

fprintf('\n   -------------------------------------------------------\n');
fprintf('   Analyzing %d mg/L to find the MOST ECONOMICAL recipe...\n', C0_input);
fprintf('   Constraint: Must reach < 5 mg/L within 60 mins.\n');
fprintf('   -------------------------------------------------------\n');

%% -------------------------------------------------------------------------
%  STEP 2: THE "ECONOMIC BRAIN" (Scanning 9000 Scenarios)
%  -------------------------------------------------------------------------
% 1. Create Grid
pH_range = linspace(2, 5, 30);
H2O2_range = linspace(1, 20, 30);
Fe_range = linspace(0.1, 2, 10);
[G_pH, G_H2O2, G_Fe] = ndgrid(pH_range, H2O2_range, Fe_range);

% 2. Calculate Kinetics (Vectorized)
f_pH = exp(-((G_pH - 3.0).^2) ./ 0.5);
f_H2O2 = (G_H2O2 ./ (5 + G_H2O2)) .* exp(-G_H2O2./30);
f_Fe = (G_Fe ./ (0.5 + G_Fe));
k_base = 0.25;
All_k = k_base .* f_pH .* f_H2O2 .* f_Fe;

% 3. Predict Final Concentration for ALL scenarios
% Formula: C_final = C0 * exp(-k * t)
All_C_final = C0_input .* exp(-All_k .* Max_Process_Time);

% 4. Find Valid Scenarios (Those that clean the water)
Valid_Indices = find(All_C_final <= Standard_Limit);

if isempty(Valid_Indices)
    % If nothing works, pick the maximum power (Emergency Mode)
    warning('Concentration too high! Switching to MAX POWER.');
    [~, Best_Idx] = max(All_k(:));
else
    % 5. Economic Selection: Pick the CHEAPEST among valid ones
    % Cost Function = (Amount of H2O2 * Price) + (Amount of Fe * Price)
    Valid_H2O2 = G_H2O2(Valid_Indices);
    Valid_Fe = G_Fe(Valid_Indices);
    
    Costs = (Valid_H2O2 .* Price_H2O2) + (Valid_Fe .* Price_Fe);
    
    [Min_Cost, Local_Idx] = min(Costs);
    Best_Idx = Valid_Indices(Local_Idx);
end

% Extract Optimal Values
Opt_pH = G_pH(Best_Idx);
Opt_H2O2 = G_H2O2(Best_Idx);
Opt_Fe = G_Fe(Best_Idx);
Opt_k = All_k(Best_Idx);

%% -------------------------------------------------------------------------
%  STEP 3: SIMULATION
%  -------------------------------------------------------------------------
t_span = [0 Max_Process_Time];
[t, C] = ode45(@(t,C) -Opt_k * C, t_span, C0_input);

% Find exact time to clean
idx_clean = find(C <= Standard_Limit, 1);
if ~isempty(idx_clean)
    Req_Time = t(idx_clean);
else
    Req_Time = Max_Process_Time;
end
Final_Eff = (C0_input - C(end)) / C0_input * 100;

%% -------------------------------------------------------------------------
%  STEP 4: DYNAMIC RECIPE
%  -------------------------------------------------------------------------
Vol_Tank = 1000;       
MW_FeSO4 = 278;        
MW_H2O2 = 34;          
Purity_H2O2 = 0.30;    

Mass_Fe = Opt_Fe * MW_FeSO4 * (Vol_Tank / 1000); 
Mass_H2O2 = (Opt_H2O2 * MW_H2O2 * (Vol_Tank / 1000)) / Purity_H2O2;

disp(' ');
disp('   >>> SMART ECONOMIC RECIPE GENERATED');
disp('   ========================================================================');
fprintf('   | Parameter             | Optimized Value | OPERATIONAL DOSAGE (Grams) |\n');
fprintf('   |-----------------------|-----------------|----------------------------|\n');
fprintf('   | 1. pH Setpoint        | pH = %-4.2f       | Adjust with Acid Pump      |\n', Opt_pH);
fprintf('   | 2. Catalyst (Fe2+)    | %-5.2f mM        | ===> %-7.1f g FeSO4.7H2O   |\n', Opt_Fe, Mass_Fe);
fprintf('   | 3. Oxidizer (H2O2)    | %-5.2f mM        | ===> %-7.1f g H2O2 (30%%)   |\n', Opt_H2O2, Mass_H2O2);
fprintf('   |-----------------------|-----------------|----------------------------|\n');
fprintf('   | Process Time          | %-5.1f Minutes     | (Target: < 60 mins)        |\n', Req_Time);
fprintf('   | Final Concentration   | %-5.2f mg/L        | (Limit: 5.0 mg/L)          |\n', C(end));
disp('   ========================================================================');

%% -------------------------------------------------------------------------
%  STEP 5: VISUALIZATION
%  -------------------------------------------------------------------------
figure(1);
plot(t, C, 'LineWidth', 2.5, 'Color', '#77AC30'); % Green for Eco-friendly
yline(Standard_Limit, '--r', 'Limit (5 mg/L)', 'LineWidth', 2);
grid on;
title(['Economic Optimization for C0 = ' num2str(C0_input) ' mg/L']);
xlabel('Time (min)'); ylabel('Concentration (mg/L)');
legend(['Optimized (Cost: ' num2str(round(Min_Cost,1)) ' units)'], 'Limit');
set(gca, 'FontSize', 12);