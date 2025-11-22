describe('Doctor Appointments Viewing Flow', () => {
    beforeEach(() => {
        cy.fixture('users').as('users');
    });

    it('should login as doctor and view appointments', function () {
        cy.task('log', { message: 'Doktor randevu görüntüleme akışı başlıyor' });

        // Intercept appointments request
        cy.intercept('GET', '**/appointments').as('getAppointments');

        cy.task('log', { message: 'Doktor olarak giriş yapılıyor' });
        // Login as doctor
        cy.login(this.users.doctor.email, this.users.doctor.password);

        cy.task('log', { message: 'Doktor paneline yönlendirme kontrol ediliyor' });
        // Verify redirect to doctor dashboard
        cy.url().should('include', '/doctor');

        // Wait for appointments to load
        cy.wait('@getAppointments');

        cy.task('log', { message: 'Doktor paneli başarıyla yüklendi' });
        cy.contains('Doktor Paneli').should('be.visible');

        cy.task('log', { message: 'İstatistik kartları kontrol ediliyor' });
        // Verify statistics cards are visible
        cy.contains('Toplam Randevu').should('be.visible');
        cy.contains('Bekleyen').should('be.visible');
        cy.contains('Onaylanan').should('be.visible');
        cy.contains('Tamamlanan').should('be.visible');

        // Verify stat numbers are displayed
        cy.get('.stat-number').should('have.length', 4);

        cy.task('log', { message: 'Randevular bölümü kontrol ediliyor' });
        // Verify appointments section
        cy.contains('Randevularım').should('be.visible');

        // Check if table is visible (if appointments exist)
        cy.get('body').then(($body) => {
            if ($body.find('table').length > 0) {
                cy.task('log', { message: 'Randevu tablosu görüntüleniyor' });
                // Verify table headers
                cy.contains('th', 'Hasta').should('be.visible');
                cy.contains('th', 'Telefon').should('be.visible');
                cy.contains('th', 'Tarih').should('be.visible');
                cy.contains('th', 'Saat').should('be.visible');
                cy.contains('th', 'Durum').should('be.visible');
            } else {
                cy.task('log', { message: 'Henüz randevu bulunmuyor' });
                // No appointments message
                cy.contains('Henüz randevunuz yok').should('be.visible');
            }
        });

        cy.task('log', { message: 'Doktor randevu görüntüleme testi tamamlandı' });
    });

    it('should display doctor name in navigation', function () {
        cy.task('log', { message: 'Doktor adı görüntüleme testi başlıyor' });

        cy.task('log', { message: 'Doktor olarak giriş yapılıyor' });
        cy.login(this.users.doctor.email, this.users.doctor.password);

        cy.task('log', { message: 'Navigasyonda doktor adı kontrol ediliyor' });
        // Verify doctor name is displayed
        cy.get('.nav-right').contains('Dr.').should('be.visible');

        cy.task('log', { message: 'Doktor adı başarıyla görüntülendi' });
    });

    it('should allow logout', function () {
        cy.task('log', { message: 'Doktor çıkış yapma testi başlıyor' });

        cy.task('log', { message: 'Doktor olarak giriş yapılıyor' });
        cy.login(this.users.doctor.email, this.users.doctor.password);
        cy.url().should('include', '/doctor');

        cy.task('log', { message: 'Çıkış butonuna tıklanıyor' });
        // Click logout button
        cy.logout();

        cy.task('log', { message: 'Login sayfasına yönlendirme kontrol ediliyor' });
        // Verify redirect to login
        cy.url().should('include', '/login');

        cy.task('log', { message: 'Çıkış işlemi başarıyla tamamlandı' });
    });
});
