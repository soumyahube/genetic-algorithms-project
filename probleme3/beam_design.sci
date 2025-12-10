function [fitness, constraints] = beam_design(x)
    // x = [largeur b, hauteur h]
    b = x(1); 
    h = x(2);

    // Paramètres
    L = 5;      // Longueur (m)
    F = 10000;  // Force (N)
    rho = 7800; // Densité (kg/m3)
    E = 2e11;   // Module d'Young (Pa)
    sigma_max = 250e6; // Contrainte admissible (Pa)
    delta_max = 0.01;  // Flèche maximale (m)

    // Fonction objectif (poids)
    weight = rho * b * h * L;

    // Contraintes
    I = b * h^3 / 12;  // Moment d'inertie
    sigma = 6 * F * L / (b * h^2);  // Contrainte de flexion
    delta = F * L^3 / (3 * E * I);  // Flèche

    // Pénalités pour contraintes violées
    penalty = 0;
    if sigma > sigma_max then
        penalty = penalty + 1e9 * (sigma - sigma_max);
    end
    if delta > delta_max then
        penalty = penalty + 1e9 * (delta - delta_max);
    end

    fitness = weight + penalty;
    constraints = [sigma, delta];
endfunction
