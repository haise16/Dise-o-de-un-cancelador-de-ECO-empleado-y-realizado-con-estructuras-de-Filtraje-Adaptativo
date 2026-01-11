clc;
close all;
clear all;
%% UNIVERSIDAD DE LAS FUERZAS ARMADAS
% NRC: 9979
% FECHA: 07-03-2023
% DOCENTE: ING. CARLOS PAUL BERNAL OÑATE
% INTEGRANTES: 
%            AGUIAR CAROLINA
%            BARAHONA BIANCO
%            CANGO DIEGO
%                                                          TRABAJO PARCIAL 3 
%% Capturar 120 segundos de una señal 
% Definir parámetros
fs = 22050; % Frecuencia de muestreo
dur = 120; % Duración de la grabación en segundos

% Crear objeto audiorecorder
recObj = audiorecorder(fs, 16, 1);

% Grabar señal de entrada
disp('Habla ahora...');
recordblocking(recObj, dur);
disp('Fin de la grabación.');
d = getaudiodata(recObj);

% Reproducir señal de entrada
disp('Reproduciendo señal de entrada...');
sound(d,fs);
audiowrite('capture.wav',d,fs);
% Grabar señal de eco
%pause(120+1); % Esperar un segundo antes de grabar la señal de eco
%disp('Habla ahora con eco...');
%recordblocking(recObj, dur);
%disp('Fin de la grabación con eco.');
%x = getaudiodata(recObj);
x = 0.5*circshift(d, round(0.23*fs));

x = d + x; % Señal con eco

pause(dur + 1)
disp('Reproduciendo señal con eco...');
sound(x,fs);
audiowrite('capture_echo.wav',x,fs);

figure();
plot([1:length(x)]/fs,[x d]);
title('Señal de Entrada con Eco x[k]');
ylabel('Amplitud');
xlabel('Tiempo [s]');
%% Leer Archivo
% [d, fs] = audioread('handel.wav');
% x = audioread('handel_echo.wav');
 % L / M = 22050Hz / fs
 %z = 22050/fs;
 %[L, MM] = rat(z);
 %fs = L*fs/MM;
 
 % Muestreo a 22050 Hz
 %dz = upsample(d, L); %Upsampling
 %xz = upsample(x, L); %Upsampling
 
% Filtro pasa-bajos con ganancia L y wc=min(pi/M, pi/L)
%wc = min(1/L,1/MM);
%ht = fir1(120,wc);
%dst = filter(ht,1,dz);
%xst = filter(ht,1,xz);
 
%d = downsample(dst,MM); %Downsampling
%x = downsample(xst,MM); %Downsampling

%disp('Reproduciendo señal de entrada...');
%sound(d,fs);
%pause(length(d)/fs + 1)
%disp('Reproduciendo señal con eco...');
%sound(x,fs);

 %% echo cancellation
 mu =  0.05;
 mu2 = 0.05;
 a = 0.1;
 lamda = 0.99;
 M = 40;

% RLS - least mean squares algorithm 
 
 Ns = length(d);
if (Ns <= M)  
    print('error: La longitud de la señal es menor que el orden del filtro.');
    return; 
end
if (Ns ~= length(x))
    print('error: La señal de entrada y la de referencia tienen longitudes diferentes.');
    return;
end

I = eye(M);
a = 0.01;
p = a * I;

x = x; 
w1 = zeros(M,1);
y = zeros(Ns, 1);
e = zeros(Ns, 1);
xx = zeros(M,1);

for n = 1:Ns
    xx = [x(n); xx(1:M-1)];
    k = (p * xx) ./ (lamda + xx' * p * xx);
    y(n) = xx'*w1;
    e(n) = d(n) - y(n);
    w1 = w1 + k * e(n);
    p = (p - k * xx' * p) ./ lamda;
    w(:,n) = w1;
    % Cálculo del MSE
    mse(n) = mean((e(n)).^2);
    % Cálculo del ERLE
    erle(n) = mean((d(n)).^2)/mean((e(n)).^2);
end

%audiowrite('result.wav',y,fs);

figure()
subplot(2,2,1)
plot([1:length(x)]/fs,x);
title('Señal de Entrada con Eco x[k]');
xlabel('Tiempo [s]');

subplot(2,2,2)
plot([1:length(d)]/fs,d);
title('Señal deseada d[k]');
xlabel('Tiempo [s]');

subplot(2,2,3)
plot([1:length(y)]/fs,y);
title('Señal Filtrada y[k]');
xlabel('Tiempo [s]');

subplot(2,2,4)
plot([1:length(e)]/fs,e);
title('Error e[k]');
xlabel('Tiempo [s]');


%% Parametro de Desempeño
K=10000;% interacciones
ENS=1000;
N=3;
varx=var(x);% POTENCIA DE LA SEÑAL
varn=1e-8;% POTENCIA DEL RUIDO 
num=1;
den=[1 1.2 .81];
Wopt=w1.';% coefientes a identificar
b = fir1(M-1,0.5);  % Coeficientes del filtro FIR

MSELMS=zeros(K,1);
MSENLMS=zeros(K,1); % acumular el error
MSERLS=zeros(K,1);
for ens=1:ENS
    
    %INICIALIZATIONS
    
    xk=zeros(N+1,1);  
    WRLS= zeros(N+1,1);
    invR=eye(N+1,N+1);
  
    for k=1:K
        xk=[x(k)
            xk(1:N)];
       
        %AGORITMO RLS 
        ek3=d(k)-WRLS.'*xk;
        vectork=invR*xk;
        kappa=vectork/(lamda+xk'*vectork);
        invR=(1/lamda)*(invR-kappa*vectork');
        WRLS=WRLS+ek3*kappa;
        MSERLS(k)=MSERLS(k)+ek3^2; 
      
        
    end %for ending k
  
end %for ending ens

MSERLS=MSERLS/ENS;
MSEmindB=10*log10(varn)*ones(K,1);

% Gráfico del MSE en función del tiempo
figure();
plot([1:length(mse)]/fs,10*log10(mse));
title('MSE - Velocidad de convergencia');
xlabel('Tiempo [s]');
ylabel('MSE [dB]');

figure();
plot([1:length(mse)]/fs,mse);
title('MSE - Velocidad de convergencia');
xlabel('Tiempo [s]');
ylabel('MSE');

figure();
plot([1:length(erle)]/fs,10*log10(erle));
title('ERLE - Perdida de retorno del eco');
xlabel('Tiempo [s]');
ylabel('MSE [dB]');

figure();
xscale=1:K;
%plot(xscale,10*log10(MSE));hold;
xlabel('k'); 
ylabel('dB');
title('MSE of convetional RLS');
plot(xscale,10*log10(MSERLS), 'k',xscale,MSEmindB,'--r');
%plot(xscale,10*log10(MSENLMS),':g');
%hold;
legend('RLS','MSE_{min}')
disp('Desajuste RLS')
desajuste = mean(MSERLS(8000:end,1))-varn
% Cálculo del costo computacional del filtro RLS
disp('Costo Computacional RLS')
cost = Ns*(4*M^2 + 4*M + 1)

%% Resultado
pause(dur + 1)
disp('Reproduciendo señal filtrada...');
sound(y, fs)