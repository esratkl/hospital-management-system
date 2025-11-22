// Custom command for login
Cypress.Commands.add('login', (email, password) => {
    cy.visit('/login');
    cy.get('input[type="email"]').type(email);
    cy.get('input[type="password"]').type(password);
    cy.get('button[type="submit"]').click();
});

// Custom command for logout
Cypress.Commands.add('logout', () => {
    cy.get('.btn-logout', { timeout: 10000 }).should('be.visible').click();
});
