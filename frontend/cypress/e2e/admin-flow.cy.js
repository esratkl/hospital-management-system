describe('Admin Dashboard Viewing Flow', () => {
    beforeEach(() => {
        cy.fixture('users').as('users');
    });

    it('should login as admin and view dashboard', function () {
        cy.task('log', { message: 'Admin paneli görüntüleme testi başlıyor' });

        cy.task('log', { message: 'Admin olarak giriş yapılıyor' });
        // Login as admin
        cy.login(this.users.admin.email, this.users.admin.password);

        cy.task('log', { message: 'Admin paneline yönlendirme kontrol ediliyor' });
        // Verify redirect to admin dashboard
        cy.url().should('include', '/admin');
        cy.contains('Admin Paneli').should('be.visible');

        cy.task('log', { message: 'Sekme butonları kontrol ediliyor' });
        // Verify tabs are visible
        cy.contains('button', 'Kullanıcılar').should('be.visible');
        cy.contains('button', 'Raporlar').should('be.visible');

        cy.task('log', { message: 'Admin paneli başarıyla yüklendi' });
    });

    it('should view users list', function () {
        cy.task('log', { message: 'Kullanıcı listesi görüntüleme testi başlıyor' });

        cy.task('log', { message: 'Admin olarak giriş yapılıyor' });
        cy.login(this.users.admin.email, this.users.admin.password);

        cy.task('log', { message: 'Kullanıcılar sekmesine tıklanıyor' });
        // Click Users tab (should be active by default)
        cy.contains('button', 'Kullanıcılar').click();

        cy.task('log', { message: 'Kullanıcı tablosu kontrol ediliyor' });
        // Verify users table
        cy.contains('Kullanıcı Listesi').should('be.visible');
        cy.contains('th', 'ID').should('be.visible');
        cy.contains('th', 'Ad').should('be.visible');
        cy.contains('th', 'Email').should('be.visible');
        cy.contains('th', 'Rol').should('be.visible');

        cy.task('log', { message: 'Kullanıcı kayıtları kontrol ediliyor' });
        // Verify at least one user exists
        cy.get('tbody tr').should('have.length.at.least', 1);

        // Verify role badges exist
        cy.get('.role-badge').should('exist');

        cy.task('log', { message: 'Kullanıcı listesi başarıyla görüntülendi' });
    });

    it('should view reports and statistics', function () {
        cy.task('log', { message: 'Raporlar ve istatistikler görüntüleme testi başlıyor' });

        cy.task('log', { message: 'Admin olarak giriş yapılıyor' });
        cy.login(this.users.admin.email, this.users.admin.password);

        cy.task('log', { message: 'Raporlar sekmesine tıklanıyor' });
        // Click Reports tab
        cy.contains('button', 'Raporlar').click();

        // Wait for reports to load
        cy.wait(1000);

        cy.task('log', { message: 'İstatistik kartları kontrol ediliyor' });
        // Verify statistics cards
        cy.contains('Toplam Randevu').should('be.visible');
        cy.contains('Bekleyen').should('be.visible');
        cy.contains('Onaylanan').should('be.visible');
        cy.contains('Tamamlanan').should('be.visible');

        // Verify stat numbers
        cy.get('.stat-number').should('have.length', 4);

        cy.task('log', { message: 'Doktor istatistikleri kontrol ediliyor' });
        // Verify doctor statistics section
        cy.contains('Doktor İstatistikleri').should('be.visible');

        cy.task('log', { message: 'Günlük randevu grafiği kontrol ediliyor' });
        // Verify daily graph section
        cy.contains('Günlük Randevu Grafiği').should('be.visible');
        cy.get('.daily-chart').should('be.visible');
        cy.get('.chart-bar').should('have.length.at.least', 1);

        cy.task('log', { message: 'Raporlar ve istatistikler başarıyla görüntülendi' });
    });

    it('should switch between tabs', function () {
        cy.task('log', { message: 'Sekmeler arası geçiş testi başlıyor' });

        cy.task('log', { message: 'Admin olarak giriş yapılıyor' });
        cy.login(this.users.admin.email, this.users.admin.password);

        cy.task('log', { message: 'Kullanıcılar sekmesinin aktif olduğu kontrol ediliyor' });
        // Start on Users tab
        cy.contains('button', 'Kullanıcılar').should('have.class', 'active');

        cy.task('log', { message: 'Raporlar sekmesine geçiliyor' });
        // Click Reports tab
        cy.contains('button', 'Raporlar').click();
        cy.contains('button', 'Raporlar').should('have.class', 'active');

        cy.task('log', { message: 'Tekrar Kullanıcılar sekmesine geçiliyor' });
        // Click back to Users tab
        cy.contains('button', 'Kullanıcılar').click();
        cy.contains('button', 'Kullanıcılar').should('have.class', 'active');

        cy.task('log', { message: 'Sekmeler arası geçiş başarıyla tamamlandı' });
    });
});
