%% 18inch GEN 1
%  Remember to adjust user defined functions

addpath(genpath("source"))
%%
rho = 1000;
g = 9.81;
scalefactor = 7;

wdepth = 1.298575*scalefactor;
cg = (2.97/1000)*scalefactor;                            %new cg 
%% Simulation Data
simu = simulationClass();               % Initialize Simulation Class
simu.simMechanicsFile = 'standalone.slx';


simu.solver = 'ode4';                   % simu.solver = 'ode4' for fixed step & simu.solver = 'ode45' for variable step 
simu.explorer='off';                    % Turn SimMechanics Explorer (on/off)
simu.startTime = 0.0;                     % Simulation Start Time [s]
simu.rampTime = 150;                       % Wave Ramp Time Length [s]
simu.endTime = 1200; %;                       % Simulation End Time [s]
% simu.dt = 0.01; 							% Simulation time-step [s]
% simu.mcrMatFile = 'mcrExample.mat';
simu.dt = 0.01; 							% Simulation time-step [s]
% simu.cicDt = 0.01;
%% Wave Information 

% No wave condition
% waves = waveClass('noWave');               % Initialize Wave Class and Specify Type
% waves.period = 6;                         % Wave Period [s]

% Regular Waves
waves = waveClass('regular');               % Initialize Wave Class and Specify Type
waves.height = 0.25;                  % Wave Height [m]
waves.period = 6;                      % Wave Period [s]         

% Regular Waves with CIC
% waves = waveClass('regularCIC');          % Initialize Wave Class and Specify Type                                 
% waves.height = .001;                         % Wave Height [m]
% waves.period = 40;                         % Wave Period [s]

% % Irregular Waves using PM Spectrum 
% waves = waveClass('irregular');           % Initialize Wave Class and Specify Type
% waves.height = 1;                 % Significant Wave Height [m]
% waves.period = 8;                    % Peak Period [s]
% waves.spectrumType = 'PM';                % Specify Wave Spectrum Type
% waves.phaseSeed = 1;                      % Phase is seeded so eta is the same

% % Irregular Waves using JS Spectrum with Equal Energy and Seeded Phase
% waves = waveClass('irregular');           % Initialize Wave Class and Specify Type
% waves.height = 2.5;                       % Significant Wave Height [m]
% waves.period = 8;                         % Peak Period [s]
% waves.spectrumType = 'JS';                % Specify Wave Spectrum Type
% waves.bem.option = 'EqualEnergy';         % Uses 'EqualEnergy' bins (default) 
% waves.phaseSeed = 1;                      % Phase is seeded so eta is the same

% % Irregular Waves using PM Spectrum with Traditional and State Space 
% waves = waveClass('irregular');           % Initialize Wave Class and Specify Type
% waves.height = 2.5;                       % Significant Wave Height [m]
% waves.period = 8;                         % Peak Period [s]
% waves.spectrumType = 'PM';                % Specify Wave Spectrum Type
% simu.stateSpace = 1;                      % Turn on State Space
% waves.bem.option = 'Traditional';         % Uses 1000 frequnecies

% % Irregular Waves with imported spectrum
% waves = waveClass('spectrumImport');      % Create the Wave Variable and Specify Type
% waves.spectrumFile = 'spectrumData.mat';  % Name of User-Defined Spectrum File [:,2] = [f, Sf]

% % Waves with imported wave elevation time-history  
%waves = waveClass('elevationImport');          % Create the Wave Variable and Specify Type
%waves.elevationFile = 'Wave053.mat';     % Name of User-Defined Time-Series File [:,2] = [time, eta]


%% Body Data
% Float
body(1) = bodyClass('hydroData/herowec_CC4_Exp.h5');    	
body(1).geometryFile = 'geometry/ConeV4.stl'; 
body(1).mass = 1.0515*scalefactor^3;%332.71;332.71
body(1).quadDrag.cd = 1.0*[1.3 0 1.3 0 1 0]; % Need to adjust this value from CFD
body(1).quadDrag.area = [0.46 0 2.88 0 0.5 0]; % Need to adjust this value from CFD
% body(1).mass = 'equilibrium';
% body(1).initial.displacement=([0,0,2]);       %Use this for Free-Decay
% body(1).nonlinearHydro = 2;
%%  MOI - Rhino
MOIx = 0.007709*scalefactor^5;
MOIy = 0.008272*scalefactor^5;
MOIz = 0.013511*scalefactor^5;
body(1).inertia = [MOIx MOIy MOIz];   



%% Constraint Parameters
% % Floating (3DOF) Joint
% % constraint(1) = constraintClass('Constraint1'); 
% % constraint(1).location = [0 0 -wdepth];   
% 
% constraint(1) = constraintClass('Constraint1'); 
% constraint(1).location = [0 0 -0.23]; 
% 
% constraint(2) = constraintClass('Constraint2'); 
% constraint(2).location = [0 0 -wdepth];
% 
% 
% constraint(3) = constraintClass('Constraint3'); 
% constraint(3).location = [0 0 -wdepth];

%% PreTension
pretension = 100 * 0.45359237*9.81;%-(0.555*4.44822)*scalefactor^3; % Unit is unclear - Newton assumption or lbs  
% pretension=(body(1).mass - 0.403215000000000*rho)*9.81;
% pto_control.pretension = pretension;
% pto_control.eqPosition = pto_control.pretension./pto_control.stiffness;

%%  PTO
pto(1) = ptoClass('PTO1');           	% Initialize PTO Class for PTO1
pto(1).location = [0 0 -(wdepth+0.23)/2]; % At the bottom of the WEC hull - PTO Connection location [m]

pto_control.stiffness =  38.58*scalefactor^2;% 0.0248905588
pto_control.pretension = pretension;
pto_control.damping = 52.275*scalefactor^(5/2);%0.0337259727
% pto_control.eqPosition = pto_control.pretension./pto_control.k;

%%
simu.cicEndTime = 60;                  %tweak cicEndTime from default 60s
l_waveheight=length(waves.height);      %makes vector for post processing
l_waveperiod=length(waves.period);       %makes vector for post processing

%% Simulink variables
% PumpVol = .351;
% AccVol = 9;                             % 2.1 4.5 9.0

%% Visualization Parameters
simu.domainSize=5;


