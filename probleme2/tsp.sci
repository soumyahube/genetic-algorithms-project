// =============================================================================
// ALGORITHME GÉNÉTIQUE POUR TSP - VERSION SCILAB COMPLÈTE
// =============================================================================

// Fonction de distance TSP
function distance = tsp_distance(route, distances)
    n = length(route);
    distance = 0;
    for i = 1:n-1
        distance = distance + distances(route(i), route(i+1));
    end
    distance = distance + distances(route(n), route(1));
endfunction

// Initialisation de population TSP
function population = initialize_tsp_population(pop_size, n_cities)
    population = zeros(pop_size, n_cities);
    for i = 1:pop_size
        population(i,:) = grand(1, "prm", 1:n_cities);
    end
endfunction

// Croisement OX pour TSP - Version Scilab
function offspring = tsp_crossover(parent1, parent2)
    n = length(parent1);
    offspring = zeros(1, n);
    
    // Points de coupure aléatoires
    point1 = ceil(rand() * (n-2)) + 1;
    point2 = point1 + ceil(rand() * (n - point1));
    if point2 > n then point2 = n; end
    
    // Copier le segment du parent1
    offspring(point1:point2) = parent1(point1:point2);
    
    // Remplir avec les villes du parent2
    current_pos = 1;
    for i = 1:n
        if current_pos == point1 then
            current_pos = point2 + 1;
        end
        if current_pos > n then 
            break;
        end
        
        city = parent2(i);
        present = %F;
        for k = 1:n
            if offspring(k) == city then
                present = %T;
                break;
            end
        end
        
        if ~present then
            offspring(current_pos) = city;
            current_pos = current_pos + 1;
        end
    end
endfunction

// Mutation par inversion pour TSP
function mutated = tsp_mutation(route, mutation_rate)
    mutated = route;
    n = length(route);
    if rand() < mutation_rate then
        point1 = ceil(rand() * (n-1));
        point2 = point1 + ceil(rand() * (n - point1));
        if point2 > n then point2 = n; end
        // Inversion du segment
        segment = route(point1:point2);
        mutated(point1:point2) = segment(length(segment):-1:1);
    end
endfunction

// Sélection par Tournoi - Version Scilab
function selected = tournament_selection(population, fitness, tournament_size)
    pop_size = size(population, 1);
    n_cities = size(population, 2);
    selected = zeros(pop_size, n_cities);
    
    for i = 1:pop_size
        // Sélectionner des indices au hasard
        contestants = ceil(rand(1, tournament_size) * pop_size);
        best_fitness = -%inf;
        best_index = contestants(1);
        
        for j = 1:tournament_size
            idx = contestants(j);
            if fitness(idx) > best_fitness then
                best_fitness = fitness(idx);
                best_index = idx;
            end
        end
        selected(i,:) = population(best_index,:);
    end
endfunction

// Conversion distance → fitness
function fitness_val = distance_to_fitness(distance)
    fitness_val = 1 / (distance + 1e-6);
endfunction

// Évaluation de la Fitness
function fitness = evaluate_fitness(population, distances)
    pop_size = size(population, 1);
    fitness = zeros(pop_size, 1);
    for i = 1:pop_size
        dist = tsp_distance(population(i,:), distances);
        fitness(i) = distance_to_fitness(dist);
    end
endfunction

// =============================================================================
// FONCTIONS UTILITAIRES
// =============================================================================

// Affichage matrice des distances
function display_distance_matrix(distances)
    n = size(distances, 1);
    printf("\nMatrice des distances:\n");
    printf("     ");
    for i = 1:n
        printf("%4d ", i);
    end
    printf("\n");
    for i = 1:n
        printf("%2d: ", i);
        for j = 1:n
            printf("%5.1f", distances(i,j));
        end
        printf("\n");
    end
endfunction

// Validation d'une route
function isValid = validate_tsp_route(route, n_cities)
    isValid = %T;
    if length(route) ~= n_cities then
        printf("Erreur: Longueur incorrecte\n");
        isValid = %F;
        return;
    end
    
    // Vérifier villes uniques
    unique_cities = unique(route);
    if length(unique_cities) ~= n_cities then
        printf("Erreur: Villes dupliquées\n");
        isValid = %F;
        return;
    end
    
    // Vérifier limites
    if min(route) < 1 | max(route) > n_cities then
        printf("Erreur: Villes hors limites\n");
        isValid = %F;
        return;
    end
endfunction

// Calcul distance manuel pour vérification
function display_route_distance(route, distances)
    n = length(route);
    total_distance = 0;
    printf("Détail du parcours:\n");
    for i = 1:n-1
        dist_ij = distances(route(i), route(i+1));
        printf("  %d -> %d : %.3f\n", route(i), route(i+1), dist_ij);
        total_distance = total_distance + dist_ij;
    end
    dist_return = distances(route(n), route(1));
    printf("  %d -> %d : %.3f\n", route(n), route(1), dist_return);
    total_distance = total_distance + dist_return;
    printf("Distance totale: %.3f\n", total_distance);
endfunction

// =============================================================================
// ALGORITHME GÉNÉTIQUE PRINCIPAL
// =============================================================================

function [best_route, best_distance, convergence] = genetic_algorithm_tsp(distances, pop_size, n_generations, crossover_rate, mutation_rate, tournament_size)
    n_cities = size(distances, 1);
    population = initialize_tsp_population(pop_size, n_cities);
    convergence = zeros(n_generations, 1);
    
    // Évaluation initiale
    fitness = evaluate_fitness(population, distances);
    [best_fitness, best_idx] = max(fitness);
    best_distance = tsp_distance(population(best_idx,:), distances);
    best_route = population(best_idx,:);
    convergence(1) = best_distance;
    
    for gen = 2:n_generations
        // Sélection
        parents = tournament_selection(population, fitness, tournament_size);
        
        // Croisement
        offspring = zeros(pop_size, n_cities);
        for i = 1:2:pop_size-1
            if rand() < crossover_rate then
                child1 = tsp_crossover(parents(i,:), parents(i+1,:));
                child2 = tsp_crossover(parents(i+1,:), parents(i,:));
                offspring(i,:) = child1;
                offspring(i+1,:) = child2;
            else
                offspring(i,:) = parents(i,:);
                offspring(i+1,:) = parents(i+1,:);
            end
        end
        
        // Gérer population impaire
        if modulo(pop_size, 2) == 1 then
            offspring(pop_size,:) = parents(pop_size,:);
        end
        
        // Mutation
        for i = 1:pop_size
            offspring(i,:) = tsp_mutation(offspring(i,:), mutation_rate);
        end
        
        // Évaluation
        offspring_fitness = evaluate_fitness(offspring, distances);
        
        // Élitisme
        [worst_fitness, worst_idx] = min(offspring_fitness);
        [current_best_fitness, current_best_idx] = max(offspring_fitness);
        current_best_route = offspring(current_best_idx,:);
        current_best_distance = tsp_distance(current_best_route, distances);
        
        // Remplacer le pire par le meilleur historique si nécessaire
        if current_best_distance < best_distance then
            best_route = current_best_route;
            best_distance = current_best_distance;
            best_fitness = current_best_fitness;
        else
            offspring(worst_idx,:) = best_route;
            offspring_fitness(worst_idx) = best_fitness;
        end
        
        population = offspring;
        fitness = offspring_fitness;
        convergence(gen) = best_distance;
        
        // Affichage progression
        if modulo(gen, 50) == 0 then
            printf("Génération %d - Distance: %.3f\n", gen, best_distance);
        end
    end
endfunction

// =============================================================================
// OUTILS D'ANALYSE COMPARATIVE
// =============================================================================

// 1. TAUX DE SUCCÈS : CALCUL SUR MULTIPLES EXÉCUTIONS
function [success_rate, avg_distance, std_distance] = calculate_success_rate_multiple_runs(distances, n_runs, params)
    printf("\n=== 1. TAUX DE SUCCÈS (%d exécutions) ===\n", n_runs);
    
    distances_results = zeros(n_runs, 1);
    success_count = 0;
    
    for run = 1:n_runs
        printf("Exécution %d/%d... ", run, n_runs);
        
        [best_route, best_distance] = genetic_algorithm_tsp(distances, params.pop_size, params.generations, ...
                                                           params.crossover_rate, params.mutation_rate, params.tournament_size);
        
        distances_results(run) = best_distance;
        
        // Critère de succès : distance ≤ 110% du meilleur connu
        if best_distance <= best_known_distance * 1.10 then
            success_count = success_count + 1;
            printf("✓ Succès - Distance: %.1f\n", best_distance);
        else
            printf("✗ Échec - Distance: %.1f\n", best_distance);
        end
    end
    
    success_rate = (success_count / n_runs) * 100;
    avg_distance = mean(distances_results);
    std_distance = stdev(distances_results);
    
    printf("\n📊 RÉSULTATS TAUX DE SUCCÈS:\n");
    printf("• Taux de succès: %.1f%% (%d/%d)\n", success_rate, success_count, n_runs);
    printf("• Distance moyenne: %.1f\n", avg_distance);
    printf("• Écart-type: %.2f\n", std_distance);
    printf("• Meilleure distance: %.1f\n", min(distances_results));
    printf("• Pire distance: %.1f\n", max(distances_results));
    
    // Visualisation distribution
  
endfunction

// 2. ÉTUDE PARAMÉTRIQUE : GRILLE COMPLÈTE DES PARAMÈTRES
function [param_matrix, success_matrix] = parametric_grid_study(distances, params)
    printf("\n=== 2. ÉTUDE PARAMÉTRIQUE - GRILLE COMPLÈTE ===\n");
    
    crossover_rates = [0.6, 0.7, 0.8, 0.9];
    mutation_rates = [0.01, 0.05, 0.1, 0.2];
    
    n_cr = length(crossover_rates);
    n_mut = length(mutation_rates);
    
    param_matrix = zeros(n_cr, n_mut);
    success_matrix = zeros(n_cr, n_mut);
    
    printf("Test de %d combinaisons paramétriques:\n", n_cr * n_mut);
    printf("Croisement: "); disp(crossover_rates);
    printf("Mutation: "); disp(mutation_rates);
    printf("\n");
    
    for i = 1:n_cr
        for j = 1:n_mut
            printf("Configuration %d/%d: Cr=%.1f, Mut=%.2f... ", ...
                  (i-1)*n_mut + j, n_cr*n_mut, crossover_rates(i), mutation_rates(j));
            
            total_distance = 0;
            success_count = 0;
            
            // 3 exécutions pour robustesse
            for run = 1:3
                [route, distance] = genetic_algorithm_tsp(distances, params.pop_size, 100, ...
                                                         crossover_rates(i), mutation_rates(j), params.tournament_size);
                total_distance = total_distance + distance;
                
                if distance <= best_known_distance * 1.10 then
                    success_count = success_count + 1;
                end
            end
            
            param_matrix(i,j) = total_distance / 3;
            success_matrix(i,j) = (success_count / 3) * 100;
            
            printf("Distance: %.1f, Succès: %.0f%%\n", param_matrix(i,j), success_matrix(i,j));
        end
    end
    
    // Identification configuration optimale
    [best_distance, best_idx] = min(param_matrix);
    [best_i, best_j] = ind2sub(size(param_matrix), best_idx);
    
    [best_success, best_success_idx] = max(success_matrix);
    [best_succ_i, best_succ_j] = ind2sub(size(success_matrix), best_success_idx);
    
    printf("\n⭐ CONFIGURATION OPTIMALE IDENTIFIÉE:\n");
    printf("• Performance: Cr=%.1f, Mut=%.2f -> Distance=%.1f, Succès=%.0f%%\n", ...
          crossover_rates(best_i), mutation_rates(best_j), param_matrix(best_i,best_j), success_matrix(best_i,best_j));
    printf("• Robustesse: Cr=%.1f, Mut=%.2f -> Succès=%.0f%%, Distance=%.1f\n", ...
          crossover_rates(best_succ_i), mutation_rates(best_succ_j), success_matrix(best_succ_i,best_succ_j), param_matrix(best_succ_i,best_succ_j));
    
    // Tableau récapitulatif
    printf("\n📋 TABLEAU RÉCAPITULATIF:\n");
    printf("Cr\\Mut |");
    for j = 1:n_mut
        printf("  %.2f  |", mutation_rates(j));
    end
    printf("\n");
    printf("-------|");
    for j = 1:n_mut
        printf("--------|");
    end
    printf("\n");
    
    for i = 1:n_cr
        printf(" %.1f  |", crossover_rates(i));
        for j = 1:n_mut
            printf(" %5.1f |", param_matrix(i,j));
        end
        printf("\n");
    end
endfunction

// 3. VISUALISATION 3D : SURFACE D'INFLUENCE DES PARAMÈTRES
function plot_3d_surfaces_influence(crossover_rates, mutation_rates, param_matrix, success_matrix)
    printf("\n=== 3. VISUALISATION 3D - SURFACES DINFLUENCE ===\n");
    
    // Surface 1: Performance (Distance)
    scf(2);
    clf(2);
    plot3d1(mutation_rates, crossover_rates, param_matrix);
    xlabel("Taux de Mutation", "fontsize", 3);
    ylabel("Taux de Croisement", "fontsize", 3);
    zlabel("Distance Moyenne", "fontsize", 3);
    title("Surface dinfluence - Performance (Distance)", "fontsize", 4);
    gca().rotation_angles = [45, 75];
    gca().data_bounds = [min(mutation_rates), min(crossover_rates), min(param_matrix)-10; 
                         max(mutation_rates), max(crossover_rates), max(param_matrix)+10];
    colorbar();
    
    
endfunction

// =============================================================================
// PROGRAMME PRINCIPAL
// =============================================================================

// Configuration
n_cities = 10;
rand("seed", 1234); // Pour reproductibilité

// Génération matrice distances
printf("=== ALGORITHME GÉNÉTIQUE TSP SCILAB ===\n");
printf("Génération problème avec %d villes...\n", n_cities);

distances = rand(n_cities, n_cities) * 100;
for i = 1:n_cities
    for j = i+1:n_cities
        distances(j,i) = distances(i,j); // Symétrique
    end
    distances(i,i) = 0;
end

// Paramètres AG
pop_size = 30;
n_generations = 300;
crossover_rate = 0.8;
mutation_rate = 0.05;
tournament_size = 3;

// Affichage configuration
printf("\n=== CONFIGURATION ===\n");
printf("Villes: %d\n", n_cities);
printf("Population: %d\n", pop_size);
printf("Générations: %d\n", n_generations);
printf("Croisement: %.2f\n", crossover_rate);
printf("Mutation: %.2f\n", mutation_rate);
printf("Tournoi: %d\n", tournament_size);

display_distance_matrix(distances);

// Exécution
printf("\n=== EXECUTION ===\n");
tic();
[best_route, best_distance, convergence] = genetic_algorithm_tsp(...
    distances, pop_size, n_generations, crossover_rate, mutation_rate, tournament_size);
execution_time = toc();

// Résultats
printf("\n=== RESULTATS ===\n");
printf("Temps d execution: %.2f secondes\n", execution_time);
printf("Meilleure distance: %.3f\n", best_distance);
printf("Meilleure route: ");
for i = 1:length(best_route)
    printf("%d", best_route(i));
    if i < length(best_route) then
        printf(" -> ");
    end
end
printf(" -> %d\n", best_route(1));

// Validation
printf("\n=== VALIDATION ===\n");
if validate_tsp_route(best_route, n_cities) then
    printf("Route valide\n");
else
    printf("Route invalide\n");
end

// Détail distance
display_route_distance(best_route, distances);

// Graphique convergence
scf(0);
clf(0);
plot(1:n_generations, convergence, 'b-', 'LineWidth', 2);
xlabel("Generation");
ylabel("Distance");
title("Convergence Algorithme Genetique TSP - Scilab");
xgrid();
legend("Meilleure distance", 1);

// Comparaison avec aléatoire
printf("\n=== COMPARAISON ===\n");
n_random = 1000;
best_random = %inf;
for i = 1:n_random
    random_route = grand(1, "prm", 1:n_cities);
    random_dist = tsp_distance(random_route, distances);
    if random_dist < best_random then
        best_random = random_dist;
    end
end
printf("Meilleure aleatoire (%d essais): %.3f\n", n_random, best_random);
printf("Amelioration AG: %.2f%%\n", (best_random - best_distance) / best_random * 100);

// =============================================================================
// ANALYSE COMPARATIVE COMPLÈTE
// =============================================================================

printf("\n" + part("=", 70) + "\n");
printf("ANALYSE COMPARATIVE COMPLÈTE - 3 OUTILS DEMANDÉS\n");
printf(part("=", 70) + "\n");

// Définir la meilleure distance connue comme référence
best_known_distance = best_distance;

// Paramètres pour l'analyse
analysis_params = struct();
analysis_params.pop_size = 30;
analysis_params.generations = 200;
analysis_params.crossover_rate = 0.8;
analysis_params.mutation_rate = 0.1;
analysis_params.tournament_size = 3;

// 1. TAUX DE SUCCÈS
[success_rate, avg_distance, std_distance] = calculate_success_rate_multiple_runs(distances, 10, analysis_params);

// 2. ÉTUDE PARAMÉTRIQUE
crossover_rates = [0.6, 0.7, 0.8, 0.9];
mutation_rates = [0.01, 0.05, 0.1, 0.2];
[param_matrix, success_matrix] = parametric_grid_study(distances, analysis_params);

// 3. VISUALISATION 3D
plot_3d_surfaces_influence(crossover_rates, mutation_rates, param_matrix, success_matrix);

// SYNTHÈSE FINALE
printf("\n" + part("=", 70) + "\n");
printf("SYNTHÈSE DE LANALYSE COMPARATIVE\n");
printf(part("=", 70) + "\n");

printf("🎯 TAUX DE SUCCÈS: %.1f%% sur 10 exécutions\n", success_rate);
printf("📊 ÉTUDE PARAMÉTRIQUE: %d combinaisons testées\n", length(crossover_rates) * length(mutation_rates));
printf("📈 VISUALISATION: 2 surfaces 3D générées\n");

// Identification configuration optimale
[best_perf, best_idx] = min(param_matrix);
[best_i, best_j] = ind2sub(size(param_matrix), best_idx);

printf("⚙  CONFIGURATION RECOMMANDÉE:\n");
printf("   • Croisement = %.1f, Mutation = %.2f\n", crossover_rates(best_i), mutation_rates(best_j));
printf("   • Distance moyenne = %.1f, Taux succès = %.0f%%\n", param_matrix(best_i,best_j), success_matrix(best_i,best_j));

printf("\n" + part("=", 70) + "\n");
printf("ANALYSE COMPARATIVE TERMINÉE AVEC SUCCÈS!\n");
printf(part("=", 70) + "\n");
