%% init_motore.m - Parametri motore asincrono 50 kW per DTC
%% Dati di targa
Pn   = 50e3;      % W (potenza meccanica)
Vn   = 400;       % V (concatenata)
fn   = 50;        % Hz
nn   = 985;       % rpm
J    = 0.3;       % kg*m^2
Vdc  = 600;       % V

%% Calcoli preliminari
p    = 3;                     % coppie polari (ns=1000 rpm -> sn=1.5%)
ns   = 60*fn/p;               % 1000 rpm
ws   = 2*pi*fn/p;             % rad/s
wm_n = 2*pi*nn/60;            % rad/s
sn   = (ns - nn)/ns;          % 0.015
Tn   = Pn/wm_n;               % Nm
Vph  = Vn/sqrt(3);            % V
w    = 2*pi*fn;               % rad/s %pulsazione elettrica %solo per test, varierà nel controllo

%% Assunzioni 
eta_n=0.96;                 % rendimento
Im_n  = 30;                   % A (corrente magnetizzante cond. nominali)
kT=2.8;                  % rapporto coppia rovesciamento/ coppia nominale
Tmax  = kT*Tn;                % Nm (coppia di rovesciamento)

%% Bilancio di potenza (solo perdite nel rame)
Pin   = Pn/eta_n;
Pag   = Pn/(1-sn);
Pcu_s = Pin - Pag;            % perdite rame statore

%% Induttanza magnetizzante
Lm = Vph/(w*Im_n);
Xm = w*Lm;%in cond. nominali?

%% Reattanza di dispersione (da Tmax, con Rs=0 nelle eq. coppia)
Xsigma = (3*Vph^2)/(2*ws*Tmax);
Lsigma = Xsigma/w;
Xls = Xsigma/2;  Xlr = Xsigma/2;
Lls = Lsigma/2;  Llr = Lsigma/2;

%% Resistenza di rotore (radice stabile, Y grande)
A2 = Tn;
B2 = -(3*Vph^2)/ws;
C2 = Tn*Xsigma^2;
Y  = (-B2 + sqrt(B2^2 - 4*A2*C2))/(2*A2);
Rr = Y*sn;

%% Resistenza di statore (radice piccola, dal bilancio perdite)
Zr   = (Rr/sn) + 1j*Xlr;
Zm   = 1j*Xm;
Zpar = (Zm*Zr)/(Zm+Zr);
Rpar = real(Zpar);
Xpar = imag(Zpar);

A3 = Pcu_s;
B3 = 2*Pcu_s*Rpar - 3*Vph^2;
C3 = Pcu_s*(Rpar^2 + (Xls+Xpar)^2);
Rs = (-B3 - sqrt(B3^2 - 4*A3*C3))/(2*A3);

%% Induttanze totali
Ls = Lm + Lls;
Lr = Lm + Llr;

%% Legge di carico
k_load = Tn / (16 * wm_n^3); %coeff. coppia di carico (che varia col cubo della velocità)

%% 10. Flusso nominale e bande di isteresi per DTC
psi_s_nom = sqrt(2)*Vph/w;          % Flusso statorico nominale di picco [Wb]
delta_psi = 0.01 * psi_s_nom;       % Banda di isteresi flusso: 1% del nominale [Wb]
delta_T   = 0.01 * Tn;              % Banda di isteresi coppia: 1% della nominale [Nm]
delta_T2   = 0.02 * Tn;              % Banda di isteresi coppia: 2% della nominale [Nm]

%% Stimatori di flusso T.D.
Ts_ctrl = 1e-4;
wc_est  = 2*pi*20;
a_est   = exp(-wc_est * Ts_ctrl);
b_est   = (1 - a_est) / wc_est;