using CSV
using DataFrames
using Plots

function derivada(x, v, m, b, k)
    kx = v
    kv = (-b*v - k*x)/m
    return kx, kv
end

function rk2(x, v, m, b, k, h)
    kx1, kv1 = derivada(x, v, m, b, k)
    kx2, kv2 = derivada(x + h*kx1, v + h*kv1, m, b, k)

    x_novo = x + (h/2) * (kx1 + kx2)
    v_novo = v + (h/2) * (kv1 + kv2)

    return x_novo, v_novo
end

function rk4(x, v, m, b, k, h)
    kx1, kv1 = derivada(x, v, m, b, k)
    kx2, kv2 = derivada(x + 0.5*h*kx1, v + 0.5*h*kv1, m, b, k)
    kx3, kv3 = derivada(x + 0.5*h*kx2, v + 0.5*h*kv2, m, b, k)
    kx4, kv4 = derivada(x + h*kx3, v + h*kv3, m, b, k)

    x_novo = x + (h/6) * (kx1 + 2*kx2 + 2*kx3 + kx4)
    v_novo = v + (h/6) * (kv1 + 2*kv2 + 2*kv3 + kv4)

    return x_novo, v_novo
end

function validacao(msg, msg_erro, tipo, permite_zero, intervalo)

    while true
        print(msg * " ")
        entrada = readline()

        min, max = intervalo
        teste_var = tryparse(tipo, entrada)

        if teste_var === nothing
            println("\n", msg_erro, "\nDigite um número válido do tipo $tipo.\n")
        elseif min <= teste_var <= max
            if permite_zero == false && teste_var == 0
                println("\n", msg_erro, "\nA entrada foi $teste_var mas o valor nao pode ser 0 \n")
            else
                return teste_var
            end
        else
            println("\n", msg_erro, "\nO valor deve estar entre $min e $max.\n")
        end
    end
end

function intervalo()
    while true
        t0 = validacao("Insira o tempo inicial das CIs (t0), o valor deve ser igual ou maior que '0': ",
            "O valor deve ser positivo!", Float64, true, [0.0, Inf])
        tf = validacao("Insira o tempo final (tf), o valor deve ser maior que '0': ",
            "O valor deve ser maior que 't0'!", Float64, false, [t0, Inf])
        h = validacao("Insira o tamanho do passo (h), o valor deve ser maior que '0': ",
            "O valor deve ser maior que '0' e menor que o tempo final $tf !", Float64, false, [0.0, tf])
        t = collect(t0:h:tf)
        tf_real = last(t)

        if abs(tf_real - tf) > 1e-9
            println("\nCom os valores entregue a simulação rodará somente até, t = $tf_real \n")
            escolha = validacao("\nDeseja continuar mesmo assim \n[1]Para sim \n[2]Para mudar os valores \nQual sua escolha:  ",
                "Entrada inválida!", Int, false, [1, 2])

            if escolha == 2
                continue
            else
                return t0, tf_real, h, t
            end
        else
            return t0, tf_real, h, t
        end
    end
end

function entrada_solucao()
    tipo_sis = validacao("Escolha um sistema:\n[1]-Superamortecido\n[2]-Criticamente amortecido\n[3]-Subamortecido\nEscolha:",
        "Os valores informados não correspondem a um sistema", Int, false, [1, 3])

    local funcao_solucao

    if tipo_sis == 1
        println("a solução é do tipo superamortecido = C1*exp(l1 * t) + C2*exp(l2 * t)")
        l1 = validacao("Digite o valor de l1: ", "Entrada inválida!", Float64, true, [-Inf, Inf])
        l2 = validacao("Digite o valor de l2: ", "Entrada inválida!", Float64, true, [-Inf, Inf])
        C1 = validacao("Digite o valor de C1: ", "Entrada inválida!", Float64, true, [-Inf, Inf])
        C2 = validacao("Digite o valor de C2: ", "Entrada inválida!", Float64, true, [-Inf, Inf])
        funcao_solucao = t -> C1*exp(l1 * t) + C2*exp(l2 * t)

    elseif tipo_sis == 2
        println("a solução é do tipo criticamente amortecido = (C1 + C2*t)*exp(l1 * t)")
        l1 = validacao("Digite o valor de l1: ", "Entrada inválida!", Float64, true, [-Inf, Inf])
        C1 = validacao("Digite o valor de C1: ", "Entrada inválida!", Float64, true, [-Inf, Inf])
        C2 = validacao("Digite o valor de C2: ", "Entrada inválida!", Float64, true, [-Inf, Inf])
        funcao_solucao = t -> (C1 + C2*t)*exp(l1 * t)

    else
        println("A solução é do tipo subamortecido = C1 * exp(α * t) * cos(ω * t + ϕ)")
        α  = validacao("Digite o valor de α: ", "Entrada inválida!", Float64, true, [-Inf, Inf])
        C1 = validacao("Digite o valor de C1: ", "Entrada inválida!", Float64, true, [-Inf, Inf])
        ω = validacao("Digite o valor de ω: ", "Entrada inválida!", Float64, true, [0.0, Inf])
        ϕ  = validacao("Digite o valor de ϕ: ", "Entrada inválida!", Float64, true, [-Inf, Inf])
        funcao_solucao = t -> C1 * exp(α * t) * cos(ω * t + ϕ)
    end

    return funcao_solucao
end

function armazenamento(m, k, b, h, rk_utilizado, t, x, v)
    if rk_utilizado == 1
        salvar_rk = "RK2"
    else
        salvar_rk = "RK4"
    end

    println("Digite o nome para salvar o arquivo (sem a extensão .txt):")
    nome = readline()
    nome = nome * ".txt"

    tabela_dados = DataFrame(Tempo = t, Posicao = x, Velocidade = v)

    CSV.write(nome, tabela_dados, header=true)

    open(nome, "a") do arq_temp
        println(arq_temp)
        println(arq_temp, "# Valores da simulacao [m,k,b,h,rk_utilizado]=[$m, $k, $b, $h, $salvar_rk]")
    end

    println("Arquivo '$nome' salvo")
end

function mostrar_dados(t, x, v)
    println("\n" * "="^60)
    println("RESULTADOS DA SIMULAÇÃO")
    println("="^60)
    println(rpad("Tempo (s)", 15), rpad("Posição (m)", 20), rpad("Velocidade (m/s)", 20))
    println("-"^60)
    for i in eachindex(t)
        println(rpad(round(t[i], digits=6), 15),
                rpad(round(x[i], digits=8), 20),
                rpad(round(v[i], digits=8), 20))
    end
    println("="^60 * "\n")
end

function busca_de_arquivo(mensagem_busca)
    arquivo_procurado= ""
    continuar_busca = true

    while continuar_busca
        println("Digite o nome do $mensagem_busca a ser analisado ou digite 'sair' para cancelar(sem a extensão .txt): ")
        arquivo_procurado = readline()
        if arquivo_procurado == "sair"
            println("Operação cancelada.")
            return ""
        end
        arquivo_procurado = arquivo_procurado * ".txt"

        if isfile(arquivo_procurado)
            println("O arquivo existe e está na pasta atual.")
            continuar_busca = false
        else
            println("O arquivo com nome '$arquivo_procurado' não foi encontrado nesta pasta.")
        end
    end

    return arquivo_procurado
end

function gerar_grafico(nome_do_arquivo1, nome_do_arquivo2, solucao_analitica)
    if nome_do_arquivo1 == ""
        println("Erro: Arquivo principal não selecionado ou inválido.")
        return
    end

    dados1 = DataFrame(CSV.File(nome_do_arquivo1, comment="#"))
    t1 = dados1.Tempo
    x1 = dados1.Posicao

    plot(t1, x1, seriestype = :scatter, label = "Simulação RK ($nome_do_arquivo1)",
         markercolor = :blue, markersize = 4, title = "Comparação de Modelos",
         xlabel = "Tempo (s)", ylabel = "Posição (m)", lw = 0,
         grid = true,gridalpha = 0.3, gridstyle = :dash)
    
    tipo_grafico = "numerico"

    if !isnothing(nome_do_arquivo2) && nome_do_arquivo2 != ""
        dados2 = DataFrame(CSV.File(nome_do_arquivo2, comment="#"))
        t2 = dados2.Tempo
        x2 = dados2.Posicao
        
        plot!(t2, x2, seriestype = :scatter, label = "Simulação RK ($nome_do_arquivo2)",
              markercolor = :green, markersize = 4, lw = 0)
        
        tipo_grafico = "num_vs_num"
    end

    if !isnothing(solucao_analitica)
        plot!(solucao_analitica, t1[begin], t1[end],
              label = "Modelo Contínuo", linecolor = :red, lw = 2)
        if tipo_grafico == "num_vs_num"
            tipo_grafico = "num_vs_num_vs_analitico"
        else
            tipo_grafico = "num_analitico"
        end
    end

    nome_grafico = replace(nome_do_arquivo1, ".txt" => "") * "_gr_$(tipo_grafico).png"
    savefig(nome_grafico)
    println("Gráfico gerado com sucesso e salvo como '$nome_grafico'")
end


function erro_relativo(arquivo_calculado, arquivo_referencia)
    if arquivo_calculado == "" || arquivo_referencia == ""
        println("Erro relativo não calculado, operação de busca cancelada.")
        return
    end

    dados_calculados = DataFrame(CSV.File(arquivo_calculado, comment="#"))
    t_calc = dados_calculados.Tempo
    x_calc = dados_calculados.Posicao

    dados_referencia = DataFrame(CSV.File(arquivo_referencia, comment="#"))
    t_ref = dados_referencia.Tempo
    x_ref = dados_referencia.Posicao

    intervalo_pico_a_pico = maximum(x_ref) - minimum(x_ref)
    if intervalo_pico_a_pico == 0.0
        intervalo_pico_a_pico = 1.0
    end

    println("\nCÁLCULO DO ERRO RELATIVO NORMALIZADO POR PROXIMIDADE TEMPORAL\n")
    tolerancia = 1e-4 
    erro_max_prox = 0.0
    sum_erro_quad = 0.0
    
    @inbounds for i in eachindex(t_calc)
        tempo_atual = t_calc[i]
        indice_ref = argmin(abs.(t_ref .- tempo_atual))

        if abs(t_ref[indice_ref] - tempo_atual) <= tolerancia
            erro_rel = (abs(x_calc[i] - x_ref[indice_ref]) / intervalo_pico_a_pico) * 100
            println("No instante t = $(tempo_atual)s (Ref: $(t_ref[indice_ref])s): Erro = $(round(erro_rel, digits=4)) %")
            
            if erro_rel > erro_max_prox
                erro_max_prox = erro_rel
            end
            sum_erro_quad = sum_erro_quad + (x_calc[i] - x_ref[indice_ref])^2
        else
            println("No instante t = $(tempo_atual)s: Sem ponto correspondente no arquivo de referência.")
        end
    end
    
    if erro_max_prox > 0.0
        println("\nO Erro Máximo Normalizado encontrado por proximidade temporal é: $(round(erro_max_prox, digits=4)) %\n")
    end
    println("\nCÁLCULO DO ERRO GLOBAL ATRAVÉS DO RMSE\n")
    erro_global_rmse = sqrt((sum_erro_quad / length(t_calc)))
    println("\nO Erro Global Acumulado (RMSE) é: $(round(erro_global_rmse, digits=8))\n")
end

function convergencia_analitica(arquivo_numerico,solucao_edo)
    if arquivo_numerico == ""
        println("Convergência analítica não calculada, operação de busca cancelada.")
        return
    end

    dados = DataFrame(CSV.File(arquivo_numerico, comment="#"))

    t = dados.Tempo
    x = dados.Posicao

    x_analitico_completo = solucao_edo.(t)
    intervalo_pico_a_pico = maximum(x_analitico_completo) - minimum(x_analitico_completo)
    
    if intervalo_pico_a_pico == 0.0
        intervalo_pico_a_pico = 1.0 
    end

    cont = 1
    sum_erro_quad = 0.0
    erro_max_comp = 0.0
    println("\nCÁLCULO DO ERRO RELATIVO NORMALIZADO PICO A PICO PONTO A PONTO\n")
    
    @inbounds for cont in eachindex(t)
        tempo_atual = t[cont]
        val_analitico = x_analitico_completo[cont]
        
        erro_ponto = (abs(x[cont] - val_analitico) / intervalo_pico_a_pico) * 100
        println("No instante t = $(tempo_atual)s (Analítico: $(round(val_analitico, digits=6))): Erro = $(round(erro_ponto, digits=4)) %")
        
        if erro_ponto > erro_max_comp
            erro_max_comp = erro_ponto
        end
        sum_erro_quad = sum_erro_quad + (x[cont] - val_analitico)^2
    end
    
    println("\nO Erro Máximo Normalizado encontrado por comparação é: $(round(erro_max_comp, digits=4)) %")
    println("\nCÁLCULO DO ERRO GLOBAL ATRAVÉS DO RMSE\n")
    erro_global_rmse = sqrt((sum_erro_quad / length(t)))
    println("\nO Erro Global Acumulado (RMSE) é: $(round(erro_global_rmse, digits=8))")

    escolher_gr = validacao("\nDeseja gerar um gráfico comparativo entre a solução analítica e a numérica? \n[1]-Sim\n[0]-Não\nEscolha: ",
        "Entrada inválida!", Int, true, [0, 1])
    if escolher_gr == 1
        gerar_grafico(arquivo_numerico, nothing, solucao_edo)
    end
end

function simulacao()

    m = validacao("Insira o valor da massa do objeto (m), o valor deve ser obrigatóriamente maior que '0':",
              "A massa do objeto deve ser maior que '0'!", Float64, false, [0.0, Inf])
    b = validacao("Insira o valor do coeficiente de atrito viscoso (b), o valor deve ser igual ou superior a '0': ",
        "O coeficiente b deve ser positivo!", Float64, true, [0.0, Inf])
    k = validacao("Insira o valor do coeficiente elástico (k), o valor deve ser igual ou superior a '0':",
        "O coeficiente k deve ser positivo!", Float64, true, [0.0, Inf])

    t0, tf, h, t = intervalo()

    x0 = validacao("Insira a posição inicial (x0): ", "Valor inválido!", Float64, true, [-Inf, Inf])
    v0 = validacao("Insira a velocidade inicial (v0): ", "Valor inválido!", Float64, true, [-Inf, Inf])

    n = length(t)
    x = zeros(n)
    v = zeros(n)
    x[1] = x0
    v[1] = v0

    metodo = validacao("Escolha um método para resolução\n[1] - RK2  \n[2] - RK4\nEscolha:",
        "Os valores informados não correspondem a um método", Int, false, [1, 2])

    # @inbounds melhora a performace de loops
    # eachindex(t) serve para iterar sobre os índices do vetor t, garantindo que o loop seja
    # eficiente e seguro mesmo que t seja um array multidimensional ou tenha um tipo de índice personalizado. 
    if metodo == 1
        tempo_calculo = @elapsed @inbounds for i in eachindex(t)[1:end-1]
            x[i+1], v[i+1] = rk2(x[i], v[i], m, b, k, h)
        end
    else
        tempo_calculo = @elapsed @inbounds for i in eachindex(t)[1:end-1]
            x[i+1], v[i+1] = rk4(x[i], v[i], m, b, k, h)
        end
    end
    
    salvar = validacao("Deseja salvar os dados? \n[1]-Sim\n[0]-Não\nEscolha: ",
        "Entrada inválida!", Int, true, [0, 1])
    if salvar == 1
        armazenamento(m, k, b, h, metodo, t, x, v)
    else
        println("Dados não salvos")
    end
    mostrar_dados(t, x, v)

    return tempo_calculo
end


function analise()
    tipo_de_analise = 1
    while tipo_de_analise != 0
        tipo_de_analise = validacao("Escolha o tipo de análise:\n[1]-Erro entre simulações\n[2]-Convergência analítica\n[3]-Geração de Gráfico\n[0]-Sair\nEscolha: ",
        "Entrada inválida!", Int, true, [0, 3])
    
        if tipo_de_analise == 1
            erro_relativo(busca_de_arquivo("arquivo numérico"), busca_de_arquivo("arquivo de referência"))
        elseif tipo_de_analise == 2
            convergencia_analitica(busca_de_arquivo("arquivo numérico"), entrada_solucao())
        elseif tipo_de_analise == 3
            tipo_de_grafico = validacao("Deseja gerar qual tipo de gráfico? \n[1]-Numérico vs Analítico\n[2]-Numérico vs Numérico\n[3]-Numérico\n[4]-Numérico vs Numérico vs Analítico\n[0]-Sair\nEscolha: ",
                "Entrada inválida!", Int, true, [0, 4])
            if tipo_de_grafico == 1
                gerar_grafico(busca_de_arquivo("arquivo numérico"),nothing, entrada_solucao())
            elseif tipo_de_grafico == 2 
                gerar_grafico(busca_de_arquivo("arquivo numérico 1 (arquivo base - o que tiver mais pontos)"),busca_de_arquivo("arquivo numérico 2"), nothing)
            elseif tipo_de_grafico == 3
                gerar_grafico(busca_de_arquivo("arquivo numérico"), nothing,nothing)
            elseif tipo_de_grafico == 4
                gerar_grafico(busca_de_arquivo("arquivo numérico 1 (arquivo que tiver mais pontos)"),busca_de_arquivo("arquivo numérico 2"), entrada_solucao())
            else
                println("Saindo da geração de gráficos...")
            end
        else
            println("Saindo da análise...")
         end
     end
end

function interface()
    println("\n" * "="^60)
    println("SIMULAÇÃO DE SISTEMAS MASSA-MOLA-AMORTECEDOR")
    println("="^60)
    println("\nEste programa simula numericamente um sistema massa-mola-amortecedor")
    println("através dos métodos de Runge-Kutta de 2ª e 4ª ordem (RK2 e RK4 respectivamente)")
    println("também permite a análise de erros relativos, comparação de resultados com soluções analíticas e geração de gráficos.")
    println("\nAs unidades inseridas devem estar de acordo com o SI e ângulos em radianos.")
    println("Use o ponto '.' como separador decimal.")
    println("-"^60)
    println("\nO que você deseja fazer?\n")
    println("[1] - Iniciar nova simulação")
    println("[2] - Iniciar nova análise")
    println("[0] - Sair do programa")
    println("-"^60)

    opcao = validacao("Sua escolha: ", "Opção inválida! Digite 0, 1 ou 2.", Int, true, [0, 2])
    return opcao
end

function main()
    tempo_total_calculo = 0.0
    memoria_total_calculo = 0
    comando = 1
    while comando == 1 || comando == 2
        comando = interface()
        if comando == 1
	    mem = @allocated begin
            	tempo = simulacao()
	    end
            tempo_total_calculo += tempo
            memoria_total_calculo += mem
        elseif comando == 2
            analise()
        end
    end
    println("\nTempo total de cálculo numérico: $(round(tempo_total_calculo, digits=6)) segundos")
    println("Memória total alocada nos cálculos: $memoria_total_calculo bytes ($(round(memoria_total_calculo/1024, digits=6)) KiB)\n")
end

main()
println("\nPrograma finalizado.\n")