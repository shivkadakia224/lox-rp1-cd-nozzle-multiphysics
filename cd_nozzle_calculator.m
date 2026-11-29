clc; clear;

g = 9.81;                  % Acceleration due to gravity (m/s^2)
P_a = 101325;              % Ambient pressure at sea level (Pa)

% Fluid Properties Package (LOX/RP-1)
gamma = 1.22;               % Ratio of specific heats 
Mw = 0.022;                 % Average exhaust molecular weight (kg/mol)
R_univ = 8314.46;           % Universal gas constant (J/kmol*K)
R = R_univ / (Mw * 1000);   % Specific gas constant (~377.93 J/kg*K)
T_c = 3570;                  % Adiabatic flame temperature in chamber (K)
P_c = 7e6;                   % Combustion chamber pressure (7 MPa / ~1015 psi)

R_throat = 0.020;           % Chosen Throat Radius = 20mm 
A_throat = pi * R_throat^2; % Area of throat [m^2]
epsilon = 12.0;             % Target Expansion Ratio (Ae/At)
R_inlet = 0.050;            % Combustion chamber inlet radius = 50mm 

alpha = 30;            % Convergence half-angle (degrees)
alpha_radians = (alpha * (pi / 180));
beta = 15;             % Divergence half-angle (degrees) 
beta_radians = (beta * (pi/180)); 

% Cone geometry
R_exit = R_throat * sqrt(epsilon);
L_converging = ((R_inlet - R_throat) / tan(alpha_radians));
L_diverging = ((R_exit - R_throat) / tan(beta_radians));

% Creating grid for cone, x = 0 at throat
dx = 0.001; % [mm]
x_converging = -L_converging:dx:0;
x_diverging = dx:dx:L_diverging;
x_axis = [x_converging, x_diverging]; % length(x_axis) = 235

% Calculating the radius wall
r_axis = zeros(size(x_axis));

for i = 1:length(x_axis)
    x_current = x_axis(i);
    
    if x_current <= 0
        % Converging cone logic
        r_axis(i) = R_throat + abs(x_current) * tan(alpha_radians);
    else
        % Diverging cone logic
        r_axis(i) = R_throat + x_current * tan(beta_radians);
    end
end

% solving for the mach number

Mach_length = zeros(size(x_axis));
options = optimset('Disp', 'off');

for j = 1:length(x_axis)
    local_area = pi * (r_axis(j))^2;
    local_epsilon = local_area / A_throat;

    % Solving for M, using the Area-Mach relation
    mach_equation = @(M) (1/M) * ((2/(gamma+1))*(1 + (gamma-1)/2 * M^2))^((gamma+1)/(2*(gamma-1))) - local_epsilon;

    if x_axis(j) <= 0
        % For subsonic flow, looking for root between 0.001 & 1.0
        Mach_length(j) = fzero(mach_equation, [0.001, 1.0], options);
    else
        % For supersonic flow, looking for root greater than 1.0
        Mach_length(j) = fzero(mach_equation, [1.0, 15.0], options);
    end
end

fprintf('Calculated Exit Mach Number: %.3f\n', Mach_length(end));

% Use the local Mach number at each point to compute the local static pressure and temperature

Pressure_list = zeros(size(x_axis));
for k = 1:length(x_axis)
    M_local = Mach_length(k);
    Pressure_list(k) = P_c * (1 + (gamma-1)/2 * M_local^2)^(-gamma/(gamma-1));   
end

Temperature_list = zeros(size(x_axis));
for l = 1:length(x_axis)
    M_local = Mach_length(l);
    Temperature_list(l) = T_c * (1 + (gamma-1)/2 * M_local^2)^(-1);
end 

mdot = (A_throat * P_c / sqrt(T_c)) * sqrt(gamma/R * (2/(gamma+1))^((gamma+1)/(gamma-1))); % mass flow rate [kg/s]
Mach_end = Mach_length(end);
Temp_final = Temperature_list(end);
Pressure_final = Pressure_list(end);
velocity_final = Mach_end * sqrt(gamma * R * Temp_final);
A_exit = epsilon * A_throat;               % exit area (m^2)
lambda = (1 + cos(beta_radians)) / 2;  
Thrust = (lambda * mdot * velocity_final) + (Pressure_final - P_a) * A_exit; % real Thrust [N]
I_sp = Thrust / (mdot * g); % specific impulse [sec]

% END OF CALCULATIONS


fprintf('Propellant Mass Flow Rate: %.3f kg/s\n', mdot);
fprintf('Exhaust Exit Velocity:     %.1f m/s\n', velocity_final);
fprintf('Sea-Level Thrust Force:    %.1f N\n', Thrust);
fprintf('Sea-Level Specific Impulse: %.1f seconds\n', I_sp);
fprintf('Inlet Radius: %.2f mm\n', R_inlet * 1000);
fprintf('Throat Radius:      %.2f mm\n', R_throat * 1000);
fprintf('Exit Radius:        %.2f mm\n', R_exit * 1000);
fprintf('Converging Length: %.2f mm\n', L_converging * 1000);
fprintf('Diverging Length:   %.2f mm\n', L_diverging * 1000);
fprintf('Total Nozzle Length:     %.2f mm\n', (L_converging + L_diverging) * 1000);
fprintf('======================================================\n');

% drawing the nozzle 

figure('Color',[1 1 1]);
% Plot the top wall profile (x vs r) in black
plot(x_axis * 1000, r_axis * 1000, 'k-', 'LineWidth', 2); 
hold on;
% Plot the bottom wall profile (x vs -r) 
plot(x_axis * 1000, -r_axis * 1000, 'k-', 'LineWidth', 2); 

grid on;
title('Parametric 2D Nozzle Profile');
xlabel('Axial Position (mm)');
ylabel('Nozzle Radius (mm)');
axis equal; % prevents MATLAB from stretching the image incorrectly

% graph the data

figure('Color',[1 1 1], 'Position', [100, 100, 800, 800]);

% Pressure Distribution (The FEA Boundary Grid)
subplot(3,1,1);
plot(x_axis * 1000, Pressure_list / 1e6, 'b-', 'LineWidth', 2.5);
grid on; hold on;
plot([0 0], [0 P_c/1e6], 'r--'); % mark throat 
title('Mechanical Loading: Internal Static Pressure Distribution');
xlabel('Axial Position (mm)'); ylabel('Pressure (MPa)');

% Temperature Distribution (The Thermal Boundary Grid)
subplot(3,1,2);
plot(x_axis * 1000, Temperature_list, 'm-', 'LineWidth', 2.5);
grid on; hold on;
plot([0 0], [0 T_c], 'r--');
title('Thermal Loading: Internal Temperature Distribution');
xlabel('Axial Position (mm)'); ylabel('Temperature (K)');

% Mach # Acceleration (The CFD Validation Curve)
subplot(3,1,3);
plot(x_axis * 1000, Mach_length, 'g-', 'LineWidth', 2.5);
grid on; hold on;
plot([0 0], [0 max(Mach_length)], 'r--');
title('Aerodynamic Profile: Flow Mach Number Acceleration');
xlabel('Axial Position (mm)'); ylabel('Mach Number (M)');

% DATA EXPORT FOR DOWNSTREAM CFD/FEA
export_data = [x_axis', Pressure_list', Temperature_list'];
csvwrite('nozzle_simulation_data.csv', export_data);
fprintf('Data successfully exported to nozzle_simulation_data.csv!\n');