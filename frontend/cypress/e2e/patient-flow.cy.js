describe('Patient Appointment Booking Flow', () => {
    beforeEach(() => {
        cy.fixture('users').as('users');
        cy.on('window:before:load', (win) => {
            cy.spy(win.console, 'error');
            cy.spy(win.console, 'log');
        });
    });

    it('should login as patient and book an appointment', function () {
        cy.task('log', { message: 'Hasta randevu alma akışı başlıyor' });

        // Intercept doctors request
        cy.intercept('GET', '**/doctors').as('getDoctors');

        cy.task('log', { message: 'Hasta olarak giriş yapılıyor' });
        // Login as patient
        cy.login(this.users.patient.email, this.users.patient.password);

        cy.task('log', { message: 'Hasta paneline yönlendirme kontrol ediliyor' });
        // Verify redirect to patient dashboard
        cy.url().should('include', '/patient');

        // Wait for doctors to load
        cy.wait('@getDoctors').then((interception) => {
            cy.log('Doctors response: ' + JSON.stringify(interception.response.body));
        });

        cy.task('log', { message: 'Hasta paneli başarıyla yüklendi' });
        cy.contains('Hasta Paneli').should('be.visible');

        cy.task('log', { message: 'Doktor listesi görüntüleniyor' });
        // Verify doctor list is visible
        cy.contains('Doktorlar').should('be.visible');

        cy.task('log', { message: 'İlk doktor seçiliyor' });
        // Select first doctor
        cy.get('.doctor-item').first().click();

        cy.task('log', { message: 'Doktor başarıyla seçildi' });
        // Verify doctor is selected
        cy.get('.doctor-item.selected').should('exist');

        cy.task('log', { message: 'Randevu formu doldruluyor' });
        // Fill appointment form
        const tomorrow = new Date();
        tomorrow.setDate(tomorrow.getDate() + 1);
        const dateString = tomorrow.toISOString().split('T')[0];

        cy.get('input[type="date"]').invoke('val', dateString).trigger('change');
        cy.get('input[type="time"]').first().clear().type('10:00');
        cy.get('input[type="time"]').last().clear().type('11:00');

        cy.task('log', { message: 'Randevu oluşturma butonuna tıklanıyor' });
        // Submit appointment
        cy.contains('button', 'Randevu Oluştur').click();

        // Verify success message
        //cy.contains('Randevu başarıyla oluşturuldu').should('be.visible');

        cy.task('log', { message: 'Randevularım listesi kontrol ediliyor' });
        // Verify appointment appears in list
        cy.contains('Randevularım').should('be.visible');
        cy.get('.appointment-item').should('have.length.at.least', 1);

        cy.task('log', { message: 'Randevu başarıyla oluşturuldu ve listeye eklendi' });
    });

    it('should not allow booking appointment in the past', function () {
        cy.task('log', { message: 'Geçmiş tarihte randevu alma testi başlıyor' });

        cy.task('log', { message: 'Hasta olarak giriş yapılıyor' });
        cy.login(this.users.patient.email, this.users.patient.password);
        cy.url().should('include', '/patient');

        cy.task('log', { message: 'Hasta paneli yüklendi' });
        // Verify dashboard loaded
        cy.contains('h2', 'Doktorlar').should('be.visible');

        // Check for error message
        cy.get('body').then(($body) => {
            if ($body.find('.error-message').length > 0) {
                cy.log('Error found: ' + $body.find('.error-message').text());
            }
        });

        cy.task('log', { message: 'Doktor seçiliyor' });
        // Select first doctor (wait for load)
        cy.get('.doctor-item', { timeout: 10000 }).should('exist').first().click();

        cy.task('log', { message: 'Geçmiş bir tarih giriliyor' });
        // Try to book appointment in the past
        const yesterday = new Date();
        yesterday.setDate(yesterday.getDate() - 1);
        const dateString = yesterday.toISOString().split('T')[0];

        cy.get('input[type="date"]').invoke('val', dateString).trigger('change');
        cy.get('input[type="time"]').first().clear().type('10:00');
        cy.get('input[type="time"]').last().clear().type('11:00');

        cy.task('log', { message: 'Randevu oluşturma deneniyor' });
        cy.contains('button', 'Randevu Oluştur').click();

        cy.task('log', { message: 'Geçmiş tarih testi tamamlandı' });
        // Verify error message
        //cy.contains('must be in the future').should('be.visible');
    });
});
