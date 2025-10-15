
clear; clc;

%% --- Funções auxiliares (trimf e defuzz centroid)
function mu = trimf_scalar(x, params)
  % params = [a b c] (triangular)
  a = params(1); b = params(2); c = params(3);
  if x <= a
    mu = 0;
  elseif x == b
    mu = 1;
  elseif x >= c
    mu = 0;
  elseif x > a && x < b
    mu = (x - a) / (b - a);
  else % x > b && x < c
    mu = (c - x) / (c - b);
  end
end

function mu_vec = trimf(x_vec, params)
  % vetoriza a trimf para um vetor/escala x_vec
  mu_vec = zeros(size(x_vec));
  for i = 1:numel(x_vec)
    mu_vec(i) = trimf_scalar(x_vec(i), params);
  end
end

function y = defuzz_centroid(x_universe, aggregated)
  % x_universe: vetor de valores
  % aggregated: valores de pertinência agregados (mesma dimensão)
  num = sum(x_universe .* aggregated);
  den = sum(aggregated);
  if den == 0
    y = mean(x_universe); % fallback defensivo
  else
    y = num / den;
  end
end

%% --- Definição das MFs
% Universos
U_in = 0:0.1:10;   % universo para comida e serviço
U_out = 0:0.1:30;  % universo para % de gorjeta (0–30%)

% Parâmetros das funções triangulares
% para entradas (Comida/Serviço): Ruim / Boa / Excelente
mf_in_ruim      = [0 0 5];
mf_in_aceitavel = [0 5 10];
mf_in_excel     = [5 10 10];

% para saída (Gorjeta): Baixa / Media / Alta
mf_out_baixa = [0 0 10];   % centrada baixa (até ~10)
mf_out_media = [5 15 25];  % média (em torno de 15)
mf_out_alta  = [15 30 30]; % alta (acima de 15 até 30)

%% --- Regras (lista): [idx_comida idx_servico idx_saida]
% idx: 1=Ruim/Aceitavel/Excelente (para entradas), 1..3 para saída
ruleList = [
  1 1 1;  % Ruim + Ruim -> Baixa
  2 2 2;  % Boa  + Bom  -> Media
  3 3 3;  % Excelente + Excelente -> Alta
  3 2 3;  % Excelente + Bom -> Alta
  2 3 3;  % Boa + Excelente -> Alta
  1 3 2;  % Ruim + Excelente -> Media (combinação mista)
];

%% --- Função principal de inferência fuzzy (Mamdani)
function out_pct = inferir_gorjeta(comida_val, servico_val)
  % usa variáveis do workspace de arquivo:
  %#ok<*NASGU>
  global U_in U_out mf_in_ruim mf_in_aceitavel mf_in_excel mf_out_baixa mf_out_media mf_out_alta ruleList

  % 1) fuzzify entradas (graus)
  mu_c = zeros(1,3);
  mu_s = zeros(1,3);
  mu_c(1) = trimf_scalar(comida_val, mf_in_ruim);
  mu_c(2) = trimf_scalar(comida_val, mf_in_aceitavel);
  mu_c(3) = trimf_scalar(comida_val, mf_in_excel);

  mu_s(1) = trimf_scalar(servico_val, mf_in_ruim);
  mu_s(2) = trimf_scalar(servico_val, mf_in_aceitavel);
  mu_s(3) = trimf_scalar(servico_val, mf_in_excel);

  % 2) inicializa saída agregada (vetor sobre U_out)
  agg_out = zeros(size(U_out));

  % 3) para cada regra: calcular firing strength e aplicar implicação (min)
  for r = 1:size(ruleList,1)
    idx_c = ruleList(r,1);
    idx_s = ruleList(r,2);
    idx_o = ruleList(r,3);

    %
    firing = min(mu_c(idx_c), mu_s(idx_s)); % operador AND = min

    if firing > 0
      % obter MF do consequente (entrada idx_o)
      if idx_o == 1
        mf_o_params = mf_out_baixa;
      elseif idx_o == 2
        mf_o_params = mf_out_media;
      else
        mf_o_params = mf_out_alta;
      end

      % função de pertinência do consequente sobre universo de saída
      mf_vals = trimf(U_out, mf_o_params);

      % implication Mamdani: truncamento por min(firing, mf_vals)
      implied = min(firing, mf_vals);

      % aggregation: max entre regras
      agg_out = max(agg_out, implied);
    end
  end

  % 4) defuzz (centróide)
  out_val = defuzz_centroid(U_out, agg_out);

  % retornar resultado (%)
  out_pct = out_val;
end

%% --- Tornando as variáveis visíveis para a função (global)
global U_in U_out mf_in_ruim mf_in_aceitavel mf_in_excel mf_out_baixa mf_out_media mf_out_alta ruleList

%% --- Testes solicitados
testes = [
  2   2;
  7   7;
  10 10;
  8   3;
  5.1 4.9;
];

disp('--- Resultados ---');
for i = 1:size(testes,1)
  c = testes(i,1);
  s = testes(i,2);
  g = inferir_gorjeta(c, s);
  printf('Comida=%.2f, Servico=%.2f -> Gorjeta = %.2f %%\n', c, s, g);
end

%% --- (Opcional) Visualizações simples
% plot das MFs
figure; hold on;
plot(U_in, trimf(U_in,mf_in_ruim)); plot(U_in, trimf(U_in,mf_in_aceitavel)); plot(U_in, trimf(U_in,mf_in_excel));
legend('Ruim','Aceitavel','Excelente'); title('Funções de Pertinencia - Entrada'); xlabel('0..10');
hold off;

figure; hold on;
plot(U_out, trimf(U_out,mf_out_baixa)); plot(U_out, trimf(U_out,mf_out_media)); plot(U_out, trimf(U_out,mf_out_alta));
legend('Baixa','Media','Alta'); title('Funções de Pertinencia - Saida (Gorjeta %)'); xlabel('0..30');
hold off;
