% Solução Procedural (Sem Lógica Nebulosa)

% 1. Definir os pontos de corte rígidos para as notas (0 a 10)
global NOTA_MINIMA_RUIM NOTA_MAXIMA_RUIM NOTA_MINIMA_BOA NOTA_MAXIMA_BOA;
NOTA_MINIMA_RUIM = 0;
NOTA_MAXIMA_RUIM = 5;
NOTA_MINIMA_BOA = 5;
NOTA_MAXIMA_BOA = 10;

% 2. Definir as gorjetas
global GORJETA_PEQUENA GORJETA_MEDIA GORJETA_GENEROSA;
GORJETA_PEQUENA = 0.05;  % 5%
GORJETA_MEDIA   = 0.10;  % 10%
GORJETA_GENEROSA = 0.15; % 15%

% 3. Função para calcular a gorjeta
function gorjeta = calcular_gorjeta_procedural(comida, servico)
    global NOTA_MAXIMA_RUIM GORJETA_PEQUENA GORJETA_MEDIA GORJETA_GENEROSA;

    if (comida <= NOTA_MAXIMA_RUIM) || (servico <= NOTA_MAXIMA_RUIM)
        gorjeta = GORJETA_PEQUENA;
        return;
    end

    if (comida >= 8) || (servico >= 8)
        gorjeta = GORJETA_GENEROSA;
        return;
    end

    gorjeta = GORJETA_MEDIA;
end

% 4. Testes
disp("--- Testes Procedurais ---");
disp(sprintf("Comida=2, Serviço=2 -> Gorjeta: %.2f%%", calcular_gorjeta_procedural(2, 2) * 100));
disp(sprintf("Comida=7, Serviço=7 -> Gorjeta: %.2f%%", calcular_gorjeta_procedural(7, 7) * 100));
disp(sprintf("Comida=10, Serviço=10 -> Gorjeta: %.2f%%", calcular_gorjeta_procedural(10, 10) * 100));
disp(sprintf("Comida=5.1, Serviço=4.9 -> Gorjeta: %.2f%%", calcular_gorjeta_procedural(5.1, 4.9) * 100));
