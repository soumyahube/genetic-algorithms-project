function [fitness, constraints] = beam_design(x)
    // x = [largeur b, hauteur h]
    b = x(1); 
    h = x(2);

    // Paramètres
    L = 5;      // Longueur (m)
    F = 10000;  // Force (N)
    rho = 7800; // Densité (kg/m3)
    E = 2e11;   // Module d’Young (Pa)
    sigma_max = 250e6; // Contrainte admissible (Pa)
    delta_max = 0.01;  // Flèche maximale (m)

    // Fonction objectif (poids)
    weight = rho * b * h * L;

    // Contraintes
    I = b * h^3 / 12;  // Moment d’inertie
    sigma = 6 * F * L / (b * h^2);  // Contrainte de flexion
    delta = F * L^3 / (3 * E * I);  // Flèche

    // Pénalités pour contraintes violées
    penalty = 0;
    if sigma > sigma_max then
        penalty = penalty + 1e6 * (sigma - sigma_max);
    end
    if delta > delta_max then
        penalty = penalty + 1e6 * (delta - delta_max);
    end

    fitness = weight + penalty;
    constraints = [sigma, delta];
endfunction

function [best_solution, best_fitness, history] = genetic_algorithm_beam(fobj, bounds, pop_size, generations, crossover_rate, mutation_rate, selection_method)
    chrom_length = 2; // Pour ce problème 2D (b, h)
    
    // Initialisation
    population = initialize_population(pop_size, chrom_length, bounds);
    best_fitness_history = zeros(generations, 1);
    avg_fitness_history = zeros(generations, 1);
    
    for gen = 1:generations
        // Evaluation
        fitness = evaluate_fitness_beam(population, fobj);
        
        // Selection
        if selection_method == 'tournament' then
            parents = tournament_selection(population, fitness, 3);
        elseif selection_method == 'rank' then
            parents = rank_selection(population, fitness);
        else // roulette par défaut
            parents = roulette_selection(population, fitness);
        end
        
        // Croisement arithmétique
        offspring = arithmetic_crossover(parents, crossover_rate, 0.5);
        
        // Mutation adaptative
        offspring = adaptive_mutation(offspring, mutation_rate, bounds, gen, generations);
        
        // Élitisme amélioré : Conservation de 5% des meilleurs individus
        [sorted_fitness, sorted_indices] = gsort(fitness, 'g', 'i'); // Tri croissant (minimisation)
        elite_count = max(1, round(0.05 * pop_size));
        
        // Évaluation de la fitness des offspring
        offspring_fitness = evaluate_fitness_beam(offspring, fobj);
        [temp, worst_indices] = gsort(offspring_fitness, 'g', 'd'); // Tri décroissant (pires en premier)
        
        // Remplacer les pires individus par les meilleurs de l'ancienne
        for k = 1:elite_count
            offspring(worst_indices(k), :) = population(sorted_indices(k), :);
        end
        
        population = offspring;
        
        // Historique
        fitness_current = evaluate_fitness_beam(population, fobj);
        [best_fitness_history(gen), best_idx] = min(fitness_current); // MINIMISATION
        avg_fitness_history(gen) = mean(fitness_current);
        
        if modulo(gen, 50) == 0 then
            printf("Generation %d, Best Fitness: %f, Average Fitness: %f\n", gen, best_fitness_history(gen), avg_fitness_history(gen));
        end
    end
    
    // Meilleure solution finale
    fitness = evaluate_fitness_beam(population, fobj);
    [best_fitness, best_idx] = min(fitness); // MINIMISATION
    best_solution = population(best_idx,:);
    
    history.best = best_fitness_history;
    history.average = avg_fitness_history;
endfunction

function fitness = evaluate_fitness_beam(population, fobj)
    // Evaluation de la fitness pour la minimisation
    pop_size = size(population, 1);
    fitness = zeros(pop_size, 1);
    for i = 1:pop_size
        fitness(i) = fobj(population(i,:));
    end
endfunction

function population = initialize_population(pop_size, chrom_length, bounds)
    // Initialisation aléatoire de la population
    population = zeros(pop_size, chrom_length);
    for i = 1:pop_size
        for j = 1:chrom_length
            population(i,j) = bounds(j,1) + (bounds(j,2) - bounds(j,1)) * rand();
        end
    end
endfunction

function offspring = arithmetic_crossover(parents, crossover_rate, alpha)
    pop_size = size(parents, 1);
    offspring = parents;
    for i = 1:2:pop_size-1
        if rand() < crossover_rate then
            // Croisement arithmétique
            offspring(i,:) = alpha * parents(i,:) + (1 - alpha) * parents(i+1,:);
            offspring(i+1,:) = alpha * parents(i+1,:) + (1 - alpha) * parents(i,:);
        end
    end
endfunction

function mutated = adaptive_mutation(offspring, mutation_rate, bounds, generation, max_generations)
    mutated = offspring;
    for i = 1:size(offspring, 1)
        for j = 1:size(offspring, 2)
            if rand() < mutation_rate then
                // Réduction progressive de l'amplitude
                scale = (1 - generation / max_generations) * 0.5;
                mutation_amount = scale * (bounds(j,2) - bounds(j,1)) * rand(1,1,'normal');
                mutated(i,j) = mutated(i,j) + mutation_amount;
                // Respect des bornes
                mutated(i,j) = max(bounds(j,1), min(bounds(j,2), mutated(i,j)));
            end
        end
    end
endfunction
