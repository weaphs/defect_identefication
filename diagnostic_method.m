%% 1. Завантаження матриць КС та встановлення параметрів сканування
clc
clear
close all 

RIFLED=1 ;% 1 - якщо нарізний, 0 - якщо гладкий КС
Path_1 = "D:\Григорій\адьюнктура\matlab_scripts\final_project\data\full_big_pit_26x30_0.3(10)x0.3.xlsx";% шлях до файлу з матрицею КС дефектної ділянки"
Path_2 = "D:\Григорій\адьюнктура\matlab_scripts\final_project\data\full_worn_land_nominal_65x75.xlsx";% шлях до файлу з матрицею КС еталонної ділянки

XLSX = 1;% 0 - якщо дані зберіг. в файлі .txt отриманого з ЛЗВ  
ay_step_num = 26;% к-ть кроків сканування в горизонт. напрямку
ax_step_num = 30;% к-ть кроків сканування в верт. напрямку
diameter = 208;%  діаметр КС в мм
ay_step = 0.3;% горизонт. та верт. крок сканування в мм
ax_step = 0.3; % верт. та верт. крок сканування в мм   
width_of_land = 6;% ширина поля в мм
ang_gr =0;% кут нарізки
if RIFLED
    width_land = width_of_land/ay_step;% ширина поля в координатних одиницях
end
grooves_depth = 4;% глибина нарізу
angle_of_grooves = 0;% кут нарізки
length_of_surf = ax_step_num*ax_step;% довжина ділянки скан. 
width_of_surf = ay_step_num*ay_step;% ширина ділянки скан.

R_d = zeros(ax_step_num,ay_step_num);% матриця КС з нульовими значеннями 

%Визначення функції що конвертує дані отримані з ЛЗВ 
function scan_surf = sensdata2mat(path, ax_step_num, ay_step_num)
    fid = fopen(path, 'r');% Завантаження файлу та зчитування даних
    data = fscanf(fid, '%c'); 
    fclose(fid);
    cleaned_data = regexprep(data, '\s+', '');% Видалення пробілів з даних
    numMeasurements = floor(length(cleaned_data) / 18);% Розбиття на блоки по 18 символів
    data_array = strings(numMeasurements, 1);
    for i = 1:numMeasurements
        data_array(i) = clean_data((i-1)*18 + 1 : i*18);
    end
    filtered_data = cellstr(extractBetween(data_array, 7, 14));% витягування вимір. радіусів (кожні 7-14 символи) 
    decimal_data = hex2dec(filtered_data);% перетворення шістнадцяткових чисел у десяткові
    scan_surf = zeros(ax_step_num,ay_step_num);%створення матриці радіусів КС з нульовими значеннями
    index = 1;%цикл для переміщення даних з массиву в матрицю
        for i = 1:size(scan_surf,1)
            if mod(i,2)==0
                for j = 1:size(scan_surf,2)
                    scan_surf(i,j)=decimal_data(index);
                    index = index +1;
                end
            else
                for j = size(scan_surf,2):-1:1
                    scan_surf(i,j)=decimal_data(index);
                    index = index +1;
                end
            end
                
        end
     scan_surf = scan_surf/1000;%конвертування даних в мм
end

% Завантажуємо зовнішні дані в змінну(матрицю) R в залежності від типу файлу
if contains(Path_1,'xlsx') % умова якщо файл Excel
    XLSX = 1;
    R_d = table2array(readtable(Path_1))/1000;% завантаження матриці координат реального дефекту
    R_d = R_d';
elseif contains(Path_1,'txt') % умова якщо файл TXT
    XLSX = 0;
    R_d=sensdata2mat(Path_1,ax_step_num,hor_step_num);
else % Умова якщо файл має інше розширення
    disp('File type error!')
end

%% 2.  Побудова дефектної та еталонної ділянок поверхні, а також поверхні
% утвореної на основі їх різниці 
% дефектна ділянка:
x = linspace(-length_of_surf/2,length_of_surf/2, ax_step_num); 
y = linspace(-width_of_surf/2,width_of_surf/2,ay_step_num);
[X,Y]=meshgrid(x,y);
R_d = R_d-min(R_d(:)); % опускання поверхню на рівень z=0 CK
surf(X,Y,R_d)
colormap("white"); 
shading faceted; 
xlabel('X','FontAngle', 'italic');
ylabel('Y','FontAngle', 'italic');
zlabel('Z','FontAngle', 'italic');
title('Дефектна ділянка, R_d','FontAngle', 'italic')
axis equal
% еталонна ділянка
R_e = zeros(ay_step_num,ax_step_num);
if RIFLED % нарізний КС
    R_e = table2array(readtable(Path_2))/1000;
    R_e = R_e';
    R_e = R_e-min(R_e(:));
end
surf(X,Y,R_e) 
axis equal
xlabel('X','FontAngle', 'italic');
ylabel('Y','FontAngle', 'italic');
zlabel('Z','FontAngle', 'italic');
title('Еталонна ділянка, R_e','FontAngle', 'italic')
% поверхня різниці дефект. та етал. ділянок 
R_dif = R_d-R_e;
R_dif = R_dif+abs(min(R_dif,[],'all'));
surf(X,Y,R_dif)
axis equal
xlabel('X','FontAngle', 'italic');
ylabel('Y','FontAngle', 'italic');
zlabel('Z','FontAngle', 'italic');
title('Поверхня на оснорві різниці R_d та R_E', 'FontAngle', 'italic')
% Видалення шороховатості визначеного рівня на R_def 
[m, n] = size(X);
for i = 1:m 
    for j = 1:n 
        if R_dif(i,j)<0 || R_dif(i,j)<0.3
            R_dif(i,j) = 0; 
        end 
    end 
end
surf(X,Y,R_dif)
axis equal
xlabel('X','FontAngle', 'italic');
ylabel('Y','FontAngle', 'italic');
zlabel('Z','FontAngle', 'italic');
title('Поверхня R_dif після видалення шороховатості','FontAngle', 'italic')

%% 3.  Кластерізація поверхні (обрано алгоритм DBSCAN)

% Будуємо вектори на основі коородинатних осей
x = X(:);
y = Y(:);
z = R_dif(:);
z(z == 0) = -2;% відривання кластерів від поверхні z=0
points = [x, y, z];% створення массиву точок points 
points = normalize(points);% Нормалізація даних

for i=1:length(points)% цикл що відриває опорну поверхню дефектів на рівень z=-2 
    if points(i,3)==0
        points(i,3)= -2;
    end
end

% Налаштування параметрів DBSCAN
epsilon = 0.25;% радіус околу (залежить від масштабу даних)
minpts = 5;% мінімальна кількість точок у кластера
labels = dbscan(points, epsilon, minpts);% Кластерізація вбудованою ф-цєю DBSCAN
z(z == -2) = 0;
% Візуалізація результатів
figure;
scatter3(x, y, z, 8, labels, 'filled');
xlabel('X','FontAngle', 'italic');
ylabel('Y','FontAngle', 'italic');
zlabel('Z','FontAngle', 'italic');
title('Кластери дефектної поверхні','FontAngle', 'italic')
colormap("default");
axis equal

%% 4. Визначення геометричних параметрів кластеру (дефекту) 
% Вибір точок визначеного кластеру
points = [X(:) Y(:) z(:) labels]; % масив точок з мітками кластерів
mask= points(:,4) == 2; % фільтр для вибору точок кластеру (для прикладу 2)
P = points(mask,1:2);% масив точок що створюють проекцію точок кластеру (основу дефекту) 
% Побудова випуклої оболонки
k = convhull(P(:,1), P(:,2));% індекси точок масиву P що є вершинами оболонки
H = P(k,:);% створення окремого масиву точок що є вершинами оболонки (контур основи)
% Визначення довжини основи L
D = pdist2(H, H);% матриця з попарними відстанями всіх точок
[L, idx] = max(D(:));% найбільша з відстаней (довжина основи, L) та її індех в масиві D
[row, col] = ind2sub(size(D), idx);% індекси точок відрізку що є найдовшим з матриці D 
A = H(row,:); B = H(col,:);% визначення координат точок A і B що є перетинами повздовжньої вісі з контуром основи
L_vec = B - A;% вектор повздовжньої осі
L_norm = norm(L_vec);
% Визначення ширини основи W 
AP = P - A;% масив векторів що з'єднують точку A та кожну точку контуру основи
cross_prod = L_vec(1)*AP(:,2) - L_vec(2)*AP(:,1);% масив площ паралелограмів (векторниих добутків) 
% з основою AB та бічною стороною AP
perp_dist = abs(cross_prod) / L_norm;% довжини перпендикулярів до з контуру до AB, як висоти вищезазначених паралелограмів
[Hmax, j] = max(perp_dist);% довжина найдовшого перпендикуляра та індекс точки контуру що є його початком 
W = Hmax*2;% ширина основи як подвоєна довжина найдовших перпендикулярів
if W > L% умова якщо отримана ширина більше довжини основи, то вони прирівнюються 
    W = L;
end
% Визначення координат точки що є центром основи
O_B = (A + B)/2;
delta_x = O_B(1,1);% зміщення центру основи по осі X
delta_y = O_B(1,2);% зміщення центру основи по осі Y
% Визначення за допомою скалярного множення вектора довжини на одиничний
% вектор осі х кут нахилу фактичного дефекту ang
ang =acos(dot(L_vec,[1,0])/L);
% Визначення максимальної глибини дефекту a_d
a_d = max(max(R_dif));
% Вивід значень отриманих геом. х-к на екран
disp(['Довжина дефекту L = ', num2str(L*ay_step), ' мм.']);
disp(['Ширина дефекту W = ', num2str(W*ay_step), ' мм']);
disp(['Координати центру основи дефекту x = ', num2str(O_B(1)), ', y = ', num2str(O_B(2))]);
disp(['Глибина дефекту a_d = ', num2str(a_d), ' мм.']);
disp(['Кут повороту основи alfa = ', num2str(ang), ' рад.']);

%% 5. Побудова моделей дефектів (на основі математичних моделей) та знаходження показника sigma 
% Створення матриці R
selected_cluster = 2;% вибір дефекту (кластеру) на сканованій поверхні, наприклад, другого
mask = (labels == selected_cluster);% Створення маски матриці для точок вибраного кластеру
R = zeros(size(R_dif));% створення спочатку порожньої матриці R
R(mask) = R_dif(mask);% запис в нову матрицю R точок лише вибраного кластеру 
defects=["раковина","тріщина","роздуття","діаметральний знос каз. част. КС",...
"діаметральний знос дул. част. КС","стирання поля та прилеглих граней нарізів (каз. част.)",...
"стирання поля та прилеглих граней нарізів (сер. част.)","викол поля нарізу"];% визначаємо дефекти що розглядаються
sigma=zeros(1,8);% ініціалізуємо порожній вектор для показників sigma
for i=1:numel(defects)% цикл що будує поверхні дефектів на основі мат. моделей і визначає показники sigma 
    Q_k=zeros(size(R_dif));
    switch i
        case 1% раковина 
            if L/W>2
                pit_Width = L/4;
            else 
                pit_Width=W/2;
            end
            a_a = a_d/2;
            a_x = L/(sqrt(pi)*2);
            a_y = pit_Width/sqrt(pi);
            Q_k=a_a*(cos(-(((X-delta_x).*cos(ang)-(Y-delta_y).*sin(ang))/a_x).^2-(((X-delta_x).*sin(ang)+(Y-delta_y).*cos(ang))/a_y).^2)+1);
            [m, n] = size(X);
            for p = 1:m 
                  for o = 1:n 
                        if -(((X(p,o)-delta_x)*cos(ang)-(Y(p,o)-delta_y)*sin(ang))/a_x)^2-(((X(p,o)-delta_x)*sin(ang)+(Y(p,o)-delta_y)*cos(ang))/a_y)^2 < -pi 
                            Q_k(p,o) = 0; 
                        end 
                  end 
            end
        case 2% тріщина
            if (L/W)<2
                crack_Width = L/10;
            else
                 crack_Width=W;
            end
            a_y= 2*a_d/crack_Width;
            a_x = L / (a_d^(1/4)*2); 
            Q_k=-abs(((X-delta_x).*sin(ang)+((Y-delta_y).*cos(ang))).*a_y)-((((X-delta_x).*cos(ang))-((Y-delta_y).*sin(ang)))/a_x).^4+a_d;
            [m, n] = size(X);
            for p = 1:m 
                for o = 1:n 
                    if Q_k(p,o) < 0 
                        Q_k(p,o) = 0; 
                    end 
                end 
            end
        case 3% роздуття
            a_x = (L/2)/pi;
            a_a = a_d/2;
            if ang>0.5
                ang_dif = 0;
            else 
                ang_dif = ang;
            end
            Q_k=a_a*(cos(((X-delta_x).*cos(ang_dif)-Y.*sin(ang_dif))/a_x)+1);
            [m, n] = size(X);
            for o = 1:m 
              for p = 1:n 
                if abs((((X(o,p)-delta_x)*cos(ang_dif)-Y(o,p)*sin(ang_dif)))/a_x) > pi 
                    Q_k(o,p) = 0; 
                end 
              end 
            end
        case 4% діаметральний знос казеної частини КС
            a_a = a_d/2;
            a_x = L/pi;
            delta_x_n = delta_x-L/2;
            if ang>0.5
                ang_dif = 0;
            else 
                ang_dif = ang;
            end
            Q_k=a_a*(cos(((X-delta_x_n).*cos(ang_dif)-Y.*sin(ang_dif))/a_x)+1);
            [m, n] = size(X);
            for o = 1:m 
                for p = 1:n 
                    if (((X(o,p)-delta_x_n)*cos(ang_dif)-Y(o,p)*sin(ang_dif)))/a_x > pi||(((X(o,p)-delta_x_n)*cos(ang_dif)-Y(o,p)*sin(ang_dif)))/a_x<0 
                        Q_k(o,p) = 0; 
                    end 
                end 
            end
        case 5% діаметральний знос дульної частини КС
            a_a = a_d/2;
            a_x = L/pi;
            delta_x_n = delta_x+L/2;
            if ang>0.5
                ang_dif = 0;
            else 
                ang_dif = ang;
            end
            Q_k=a_a*(cos(((X-delta_x_n).*cos(ang_dif)-Y.*sin(ang_dif))/a_x)+1);
            [m, n] = size(X);
            for o = 1:m 
                for p = 1:n 
                  if ((X(o,p)-delta_x_n)*cos(ang_dif)-Y(o,p)*sin(ang_dif))/a_x < -pi|| ((X(o,p)-delta_x_n)*cos(ang_dif)-Y(o,p)*sin(ang_dif))/a_x>0 
                    Q_k(o,p) = 0; 
                  end 
                end 
            end
        case 6% стирання поля та прилеглих граней нарізів (каз. част.)
            a_a = a_d/2;
            a_x=L/pi;
            a_y = width_land/ (a_d^(1/4)*2);
            delta_x_n = delta_x-L/4;
            Q_k=((((X-delta_x_n).*sin(ang_gr)+(Y-delta_y).*cos(ang_gr))./a_y).^4) + a_a*cos(((X-delta_x_n).*cos(ang_gr)-(Y-delta_y).*sin(ang_gr))./a_x+1)+a_a;
            [m, n] = size(X);
            for o = 1:m  
                 for p = 1:n  
                     if((X(o,p)-delta_x_n).*cos(ang_gr)-(Y(o,p)-delta_y).*sin(ang_gr))/a_x+1>pi || ((X(o,p)-delta_x_n).*cos(ang_gr)-(Y(o,p)-delta_y).*sin(ang_gr))/a_x+1<0
                          Q_k(o,p) = 0;
                     elseif Q_k(o,p)>a_d
                          Q_k(o,p)=0;
                     end  
                 end  
            end
        case 7% стирання поля та прилеглих граней нарізів (сер. част.)
            a_y = width_land/(a_d^(1/4)*2);
            delta_x_n = delta_x-L/4;
            Q_k=((((X-delta_x_n).*sin(ang_gr)+(Y-delta_y).*cos(ang_gr))./a_y).^4);
            [m, n] = size(X);
            for o = 1:m  
                for p = 1:n  
                    if Q_k(o,p)>a_d||abs((X(o,p)-delta_x)*cos(ang_gr)-(Y(o,p)-delta_y)*sin(ang_gr))>=L/2 
                       Q_k(o,p)=0; 
                    end
                end  
            end
        case 8% викол поля нарізу
             W_m = width_land;
             L_m = sqrt(L^2+W_m^2);
             Q_k = zeros(size(X));
             condition_1 = abs((X-delta_x) * cos(ang_gr) - (Y-delta_y) * sin(ang_gr)) <= L_m/2-1;
             condition_2 = abs((X-delta_x) * sin(ang_gr) + (Y-delta_y) * cos(ang_gr)) <= W_m/2;
             Q_k(condition_1 & condition_2) = a_d-0.3; 
    end
    disp(size(X));
    disp(size(Y));
    disp(size(Q_k));
    figure
    surf(X,Y,Q_k, 'FaceColor','r');
    hold on;
    surf(X,Y,R, 'FaceColor','interp'); 
    xlabel('X','FontAngle', 'italic');
    ylabel('Y','FontAngle', 'italic');
    zlabel('Z','FontAngle', 'italic');
    title(defects(i),'FontAngle', 'italic')
    hold off;
    R_norm = R / max(R, [], 'all');% нормалізація матриці R
    Q_k_norm = Q_k / max(Q_k, [], 'all');% нормалізація матриці Q_k
    diff_mat = (R_norm - Q_k_norm).^2;% визначення СКЗ
    sigma(i) = sqrt(mean(diff_mat, 'all'));
end
% побудова підсумкової таблиці
T = table(sigma(:), VariableNames="sigma", RowNames=cellstr(defects));
disp(T);
disp("Остаточний результат діагностування")
omega_LW=L/W;% визначення додаткового показника
omega_adW=a_d/W;% визначення додаткогового показника
disp("Omega L/W = ", omega_LW);
disp("Omega a_d/W = ", omega_adW);
disp("sigma = ", min(sigma));