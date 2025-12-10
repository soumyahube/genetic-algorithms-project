// PROBILMATIQUE 1

// Fonction a maximiser
function y = objective_function(x)
    // Fonction objectif a maximiser
    y = x * sin(10 * %pi * x) + 1.0;
endfunction

// Initialisation de la Population
function population = initialize_population(pop_size, chrom_length, bounds)
    // Initialisation aleatoire de la population
    population = zeros(pop_size, chrom_length);
    for i = 1:pop_size
        population(i,:) = bounds(1) + (bounds(2) - bounds(1)) * rand(1, chrom_length);
    end
endfunction

// Evaluation de la Fitness
function fitness = evaluate_fitness(population, fobj)
    // Evaluation de la fitness de chaque individu
    pop_size = size(population, 1);
    fitness = zeros(pop_size, 1);
    for i = 1:pop_size
        fitness(i) = fobj(population(i));
    end
endfunction

// Selection par Tournoi
function selected = tournament_selection(population, fitness, tournament_size)
    pop_size = size(population, 1);
    selected = zeros(pop_size, size(population, 2));
    
    for i = 1:pop_size
        // Sélection aléatoire de k individus
        contestants_indices = grand(1, "prm", 1:pop_size);
        contestants_indices = contestants_indices(1:tournament_size);
        
        // Selection du meilleur parmi les k individus
        best_fitness = -%inf;
        best_index = contestants_indices(1);
        
        for j = 1:tournament_size
            idx = contestants_indices(j);
            if fitness(idx) > best_fitness then
                best_fitness = fitness(idx);
                best_index = idx;
            end
        end
        
        selected(i,:) = population(best_index,:);
    end
endfunction

// Selection par Rang
function selected = rank_selection(population, fitness)
    pop_size = size(population, 1);
    
    // Tri des individus par fitness (du meilleur au pire)
    [sorted_fitness, sorted_indices] = gsort(fitness, 'g', 'i'); // Tri croissant
    sorted_indices = sorted_indices($:-1:1); // Inverser pour avoir meilleur en premier
    sorted_fitness = sorted_fitness($:-1:1);
    
    // Attribution des rangs (meilleur = rang le plus élevé = pop_size)
    ranks = pop_size:-1:1;
    
    // Probabilité proportionnelle au rang
    prob = ranks / sum(ranks);
    cumulative_prob = cumsum(prob);
    
    selected = zeros(pop_size, size(population, 2));
    for i = 1:pop_size
        r = rand();
        idx = find(cumulative_prob >= r, 1);
        selected(i,:) = population(sorted_indices(idx),:);
    end
endfunction

// Selection par Roulette (pour complétude)
function selected = roulette_selection(population, fitness)
    pop_size = size(population, 1);
    
    // Conversion en probabilités (fitness positives)
    min_fit = min(fitness);
    if min_fit < 0 then
        adjusted_fitness = fitness - min_fit + 1e-6;
    else
        adjusted_fitness = fitness + 1e-6;
    end
    
    prob = adjusted_fitness / sum(adjusted_fitness);
    cumulative_prob = cumsum(prob);
    
    selected = zeros(pop_size, size(population, 2));
    for i = 1:pop_size
        r = rand();
        idx = find(cumulative_prob >= r, 1);
        selected(i,:) = population(idx,:);
    end
endfunction

// Croisement
function offspring = crossover(parents, crossover_rate)
    pop_size = size(parents, 1);
    chrom_length = size(parents, 2);
    offspring = parents; // Par défaut, on garde les parents
    
    for i = 1:2:pop_size-1
        if rand() < crossover_rate then
            // Croisement à un point
            crossover_point = ceil(rand() * (chrom_length - 1));
            temp1 = parents(i,:);
            temp2 = parents(i+1,:);
            
            offspring(i,:) = [temp1(1:crossover_point), temp2(crossover_point+1:chrom_length)];
            offspring(i+1,:) = [temp2(1:crossover_point), temp1(crossover_point+1:chrom_length)];
        end
    end
endfunction

// Mutation
function mutated = mutation(offspring, mutation_rate, bounds)
    mutated = offspring;
    for i = 1:size(offspring, 1)
        for j = 1:size(offspring, 2)
            if rand() < mutation_rate then
                // Mutation gaussienne
                mutated(i,j) = mutated(i,j) + 0.1 * (bounds(2) - bounds(1)) * rand(1,1,'normal');
                // Contrainte aux bornes
                mutated(i,j) = max(bounds(1), min(bounds(2), mutated(i,j)));
            end
        end
    end
endfunction

// Algorithme Genetique Principal
function [best_solution, best_fitness, history] = genetic_algorithm(fobj, bounds, pop_size, generations, crossover_rate, mutation_rate, selection_method)
    chrom_length = 1; // Pour ce probleme 1D
    
    // Initialisation
    population = initialize_population(pop_size, chrom_length, bounds);
    best_fitness_history = zeros(generations, 1);
    avg_fitness_history = zeros(generations, 1);
    
    for gen = 1:generations
        // Evaluation
        fitness = evaluate_fitness(population, fobj);
        
        // Selection
        if selection_method == 'tournament' then
            parents = tournament_selection(population, fitness, 3);
        elseif selection_method == 'rank' then
            parents = rank_selection(population, fitness);
        else // roulette par défaut
            parents = roulette_selection(population, fitness);
        end
        
        // Croisement
        offspring = crossover(parents, crossover_rate);
        
        // Mutation
        offspring = mutation(offspring, mutation_rate, bounds);
        
        // Élitisme amélioré : Conservation de 5% des meilleurs individus
        // Tri des fitness par ordre décroissant (meilleurs en premier)
        [sorted_fitness, sorted_indices] = gsort(fitness, 'g', 'd');
        elite_count = max(1, round(0.05 * pop_size)); // Au moins 1 individu
        
        // Évaluation de la fitness des offspring pour trouver les pires
        offspring_fitness = evaluate_fitness(offspring, fobj);
        [temp, worst_indices] = gsort(offspring_fitness, 'g', 'i'); // Tri croissant (pires en premier)
        
        // Remplacer les pires individus de la nouvelle génération par les meilleurs de l'ancienne
        for k = 1:elite_count
            offspring(worst_indices(k), :) = population(sorted_indices(k), :);
        end
        
        population = offspring;
        
        // Historique
        fitness_current = evaluate_fitness(population, fobj);
        [best_fitness_history(gen), best_idx] = max(fitness_current);
        avg_fitness_history(gen) = mean(fitness_current);
        
        if modulo(gen, 50) == 0 then
            printf("Generation %d, Best Fitness: %f, Average Fitness: %f\n", gen, best_fitness_history(gen), avg_fitness_history(gen));
        end
    end
    
    // Meilleure solution finale
    fitness = evaluate_fitness(population, fobj);
    [best_fitness, best_idx] = max(fitness);
    best_solution = population(best_idx,:);
    
    history.best = best_fitness_history;
    history.average = avg_fitness_history;
endfunction
