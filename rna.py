# Passo 1: Importação das Bibliotecas Necessárias
import numpy as np

# A classe da Rede Neural (RNA)
class RedeNeuralSimples:
    
    # Passo 2: Definição da Função Sigmoide 
    def sigmoid(self, x):
        return 1 / (1 + np.exp(-x))

    # Função para o cálculo do delta (derivada da sigmoide) 
    def sigmoid_derivative(self, x):
        return x * (1 - x)

    def __init__(self):
        # Inicializa um gerador de números aleatórios para garantir pesos consistentes
        np.random.seed(1)
        
        
        # Uma única camada com 3 entradas e 1 saída (pesos entre a entrada e a saída)
        # Valores entre -1 e 1, com média 0.
        self.sinapse_pesos = 2 * np.random.random((3, 1)) - 1

    # Função de Treinamento
    def treinar(self, entradas_X, saidas_y, iteracoes):
        for iteracao in range(iteracoes):
            # Passo 5.a: Propagação para frente (Forward Propagation)
            # O cálculo é feito pelo produto escalar das entradas e dos pesos
            camada_entrada = entradas_X
            saida_calculada = self.sigmoid(np.dot(camada_entrada, self.sinapse_pesos))

            
            erro = saidas_y - saida_calculada

            # Calcula o delta (ajuste dos pesos) 
            # Multiplica o erro pela derivada da sigmoide para a saída calculada
            delta = erro * self.sigmoid_derivative(saida_calculada)

            # Atualize os pesos da sinapse 
            # Ajusta os pesos de forma proporcional ao erro e ao delta
            ajuste_peso = np.dot(camada_entrada.T, delta)
            self.sinapse_pesos += ajuste_peso

        
        print(f"Pesos da Sinapse Após o Treinamento (Iterações: {iteracoes}):")
        print(self.sinapse_pesos)
        print("\nSaída da Rede Neural Após o Treinamento:")
        print(saida_calculada)


# Matriz de Entrada X: (3 entradas x 3 exemplos)
# O último valor de cada linha é o que determina a saída binária.
entradas_X = np.array([
    [0, 0, 1],
    [1, 1, 1],
    [1, 0, 1],
    [0, 1, 1]
])

# Matriz de Saída y (Transposta para o formato correto):
# Define os resultados esperados para cada linha de entrada.
saidas_y = np.array([[0, 1, 1, 0]]).T

rede = RedeNeuralSimples()

# Treinamento com 10.000 iterações
rede.treinar(entradas_X, saidas_y, 10000)